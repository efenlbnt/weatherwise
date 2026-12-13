import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/app/app.dart';

void main() {
  testWidgets('app starts and shows WeatherWise', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WeatherWiseApp()));
    await tester.pumpAndSettle();

    expect(find.text('WeatherWise'), findsOneWidget);
  });
}
