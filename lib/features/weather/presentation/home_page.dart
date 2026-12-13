import 'package:material_ui/material_ui.dart';

/// Temporary placeholder; the real home screen arrives in step 04.
class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('WeatherWise')),
      body: Center(
        child: ExcludeSemantics(
          child: Icon(
            Icons.wb_sunny_outlined,
            size: 96,
            color: colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
