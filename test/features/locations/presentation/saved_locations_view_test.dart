import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/locations/presentation/saved_locations_view.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

import '../../../helpers/locations.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late List<Location> locations;
  late List<(int, int)> reorders;
  late List<Location> removed;
  late List<Location> selected;

  setUp(() {
    locations = [istanbul, ankara, izmir];
    reorders = [];
    removed = [];
    selected = [];
  });

  /// Pumps the view over [locations], applying removals and reorders to it
  /// the way the documented callback contracts require.
  Future<void> pumpView(WidgetTester tester) => tester.pumpApp(
    StatefulBuilder(
      builder: (context, setState) => SavedLocationsView(
        locations: locations,
        onReorder: (oldIndex, newIndex) => setState(() {
          reorders.add((oldIndex, newIndex));
          final target = oldIndex < newIndex ? newIndex - 1 : newIndex;
          locations.insert(target, locations.removeAt(oldIndex));
        }),
        onRemove: (location) => setState(() {
          removed.add(location);
          locations.remove(location);
        }),
        onSelect: selected.add,
      ),
    ),
  );

  List<String> shownNames(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
      (tile.title! as Text).data!,
  ];

  /// Long-presses the row named [name] and drags it vertically by [dy].
  Future<void> dragRow(WidgetTester tester, String name, double dy) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.text(name)),
    );
    await tester.pump(kLongPressTimeout + kPressTimeout);
    // Several small moves, like a finger: the list only reacts to movement.
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, dy / 10));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state when there are no locations', (
    tester,
  ) async {
    locations = [];
    await pumpView(tester);

    expect(find.text('No cities yet'), findsOneWidget);
    expect(
      find.text('Search for a city and add it to see it here.'),
      findsOneWidget,
    );
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('lists the locations in order with their region line', (
    tester,
  ) async {
    await pumpView(tester);

    expect(shownNames(tester), ['Istanbul', 'Ankara', 'Izmir']);
    expect(find.text('Istanbul, Türkiye'), findsOneWidget);
    expect(find.text('No cities yet'), findsNothing);
  });

  testWidgets('tapping a row selects that location', (tester) async {
    await pumpView(tester);

    await tester.tap(find.text('Ankara'));

    expect(selected, [ankara]);
    expect(removed, isEmpty);
    expect(reorders, isEmpty);
  });

  group('swipe to remove', () {
    testWidgets('swiping a row towards the start removes it', (tester) async {
      await pumpView(tester);

      await tester.drag(find.text('Ankara'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(removed, [ankara]);
      expect(shownNames(tester), ['Istanbul', 'Izmir']);
      expect(selected, isEmpty);
    });

    testWidgets('swiping towards the end does nothing', (tester) async {
      await pumpView(tester);

      await tester.drag(find.text('Ankara'), const Offset(600, 0));
      await tester.pumpAndSettle();

      expect(removed, isEmpty);
      expect(shownNames(tester), ['Istanbul', 'Ankara', 'Izmir']);
    });

    testWidgets('removing the last row leaves the empty state', (tester) async {
      locations = [istanbul];
      await pumpView(tester);

      await tester.drag(find.text('Istanbul'), const Offset(-600, 0));
      await tester.pumpAndSettle();

      expect(removed, [istanbul]);
      expect(find.text('No cities yet'), findsOneWidget);
    });
  });

  group('drag to reorder (classic onReorder indices)', () {
    testWidgets('moving the first row below the second reports (0, 2)', (
      tester,
    ) async {
      await pumpView(tester);
      final rowHeight = tester.getSize(find.byType(ListTile).first).height;

      await dragRow(tester, 'Istanbul', rowHeight * 1.2);

      expect(reorders, [(0, 2)]);
      expect(shownNames(tester), ['Ankara', 'Istanbul', 'Izmir']);
    });

    testWidgets('moving the first row to the bottom reports (0, 3)', (
      tester,
    ) async {
      await pumpView(tester);
      final rowHeight = tester.getSize(find.byType(ListTile).first).height;

      await dragRow(tester, 'Istanbul', rowHeight * 2.5);

      expect(reorders, [(0, 3)]);
      expect(shownNames(tester), ['Ankara', 'Izmir', 'Istanbul']);
    });

    testWidgets('moving the last row to the top reports (2, 0)', (
      tester,
    ) async {
      await pumpView(tester);
      final rowHeight = tester.getSize(find.byType(ListTile).first).height;

      await dragRow(tester, 'Izmir', -rowHeight * 2.5);

      expect(reorders, [(2, 0)]);
      expect(shownNames(tester), ['Izmir', 'Istanbul', 'Ankara']);
    });

    testWidgets('dropping a row where it started reports nothing', (
      tester,
    ) async {
      await pumpView(tester);

      await dragRow(tester, 'Ankara', 4);

      expect(reorders, isEmpty);
      expect(shownNames(tester), ['Istanbul', 'Ankara', 'Izmir']);
    });
  });
}
