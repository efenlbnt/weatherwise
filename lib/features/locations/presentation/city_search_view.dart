import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/presentation/location_subtitle.dart';
import 'package:weatherwise/features/locations/presentation/locations_message.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Body of the city search screen: a debounced search field and its results.
class CitySearchView extends StatefulWidget {
  const new({
    required this.onSearch,
    required this.onAdd,
    required this.savedIds,
    super.key,
  });

  /// Looks up [Location]s for a non-empty, trimmed query.
  final Future<Result<List<Location>>> Function(String query) onSearch;

  /// Called when the "add" button of a result is pressed.
  final ValueChanged<Location> onAdd;

  /// Ids of already saved locations; their "add" button is disabled.
  final Set<int> savedIds;

  @override
  State<CitySearchView> createState() => _CitySearchViewState();
}

class _CitySearchViewState extends State<CitySearchView> {
  static const _debounce = Duration(milliseconds: 350);
  static const _maxContentWidth = 640.0;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _timer;

  /// Bumped on every query change; a response is shown only if it still
  /// belongs to the latest request.
  int _requestId = 0;
  String _query = '';
  bool _loading = false;
  Result<List<Location>>? _result;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final query = text.trim();
    if (query == _query) {
      // Still rebuild so the clear button follows the raw text.
      setState(() {});
      return;
    }

    _timer?.cancel();
    final requestId = ++_requestId;
    setState(() {
      _query = query;
      _result = null;
      _loading = query.isNotEmpty;
    });
    if (query.isNotEmpty) {
      _timer = Timer(_debounce, () => _search(query, requestId));
    }
  }

  Future<void> _search(String query, int requestId) async {
    final result = await widget.onSearch(query);
    if (!mounted || requestId != _requestId) return;
    setState(() {
      _result = result;
      _loading = false;
    });
  }

  void _retry() {
    _timer?.cancel();
    final requestId = ++_requestId;
    setState(() {
      _result = null;
      _loading = true;
    });
    unawaited(_search(_query, requestId));
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.words,
                autocorrect: false,
                onChanged: _onChanged,
                decoration: InputDecoration(
                  hintText: l10n.citySearchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: _clear,
                          tooltip: l10n.citySearchClear,
                          icon: const Icon(Icons.clear),
                        ),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(28)),
                  ),
                ),
              ),
            ),
            Expanded(child: _buildBody(l10n)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_query.isEmpty) {
      return LocationsMessage(
        icon: Icons.travel_explore,
        title: l10n.citySearchPrompt,
      );
    }
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return switch (_result) {
      // Unreachable: a non-empty query is either loading or has a result.
      null => const SizedBox.shrink(),
      Failure(:final failure) => LocationsMessage(
        icon: failure is NetworkFailure ? Icons.wifi_off : Icons.error_outline,
        title: l10n.citySearchErrorTitle,
        body: failure is NetworkFailure ? l10n.errorNetwork : l10n.errorGeneric,
        action: FilledButton.tonalIcon(
          onPressed: _retry,
          icon: const Icon(Icons.refresh),
          label: Text(l10n.retry),
        ),
      ),
      Success(value: []) => LocationsMessage(
        icon: Icons.search_off,
        title: l10n.citySearchNoResults(_query),
      ),
      Success(value: final locations) => ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: locations.length,
        itemBuilder: (context, index) {
          final location = locations[index];
          return _ResultTile(
            location: location,
            saved: widget.savedIds.contains(location.id),
            onAdd: widget.onAdd,
          );
        },
      ),
    };
  }
}

class _ResultTile extends StatelessWidget {
  const new({required this.location, required this.saved, required this.onAdd});

  final Location location;
  final bool saved;
  final ValueChanged<Location> onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subtitle = locationSubtitle(location);

    return ListTile(
      leading: const Icon(Icons.location_on_outlined),
      title: Text(location.name),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: IconButton(
        onPressed: saved ? null : () => onAdd(location),
        tooltip: saved
            ? l10n.citySearchAlreadySaved(location.name)
            : l10n.citySearchAdd(location.name),
        icon: Icon(saved ? Icons.check_circle : Icons.add_circle_outline),
      ),
    );
  }
}
