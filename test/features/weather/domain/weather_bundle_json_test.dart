import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

import '../../../helpers/weather.dart';

void main() {
  final bundle = weatherBundle();

  // Through real JSON text, as the cache stores it.
  Map<String, dynamic> encoded() =>
      jsonDecode(jsonEncode(bundle.toJson())) as Map<String, dynamic>;

  test('a bundle survives a JSON round trip unchanged', () {
    expect(WeatherBundle.fromJson(encoded()), bundle);
  });

  test('wall-clock times stay UTC-flagged', () {
    final decoded = WeatherBundle.fromJson(encoded());

    expect(decoded.current.time.isUtc, isTrue);
    expect(decoded.hourly.every((hour) => hour.time.isUtc), isTrue);
    expect(
      decoded.daily.every(
        (day) => day.date.isUtc && day.sunrise.isUtc && day.sunset.isUtc,
      ),
      isTrue,
    );
  });

  test('fetchedAt keeps pointing at the same instant', () {
    final decoded = WeatherBundle.fromJson(encoded());

    expect(decoded.fetchedAt.isAtSameMomentAs(bundle.fetchedAt), isTrue);
    expect(decoded.fetchedAt.isUtc, bundle.fetchedAt.isUtc);
  });

  // A local DateTime is written without an offset, so it is read back as a
  // local time of whatever zone the device is in then: the instant only
  // survives while the zone stays the same. The repository therefore stamps
  // fetchedAt with toUtc().
  test('a local fetchedAt loses its UTC flag, which is why the repository '
      'stamps toUtc()', () {
    final local = DateTime(2026, 12, 13, 20, 30);
    final json = jsonDecode(
      jsonEncode(bundle.copyWith(fetchedAt: local).toJson()),
    ) as Map<String, dynamic>;

    final decoded = WeatherBundle.fromJson(json);

    expect(decoded.fetchedAt.isUtc, isFalse);
  });

  test('conditions are stored by name', () {
    final json = encoded();

    expect(
      (json['current'] as Map<String, dynamic>)['condition'],
      bundle.current.condition.name,
    );
  });

  test('an unknown condition name becomes WeatherCondition.unknown', () {
    final json = encoded();
    (json['current'] as Map<String, dynamic>)['condition'] = 'hail';

    expect(
      WeatherBundle.fromJson(json).current.condition,
      WeatherCondition.unknown,
    );
  });
}
