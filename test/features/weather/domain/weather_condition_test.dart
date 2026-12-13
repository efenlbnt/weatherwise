import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

void main() {
  group('WeatherCondition.fromWmoCode', () {
    const documented = <int, WeatherCondition>{
      0: WeatherCondition.clear,
      1: WeatherCondition.clear,
      2: WeatherCondition.partlyCloudy,
      3: WeatherCondition.cloudy,
      45: WeatherCondition.fog,
      48: WeatherCondition.fog,
      51: WeatherCondition.drizzle,
      53: WeatherCondition.drizzle,
      55: WeatherCondition.drizzle,
      56: WeatherCondition.freezingRain,
      57: WeatherCondition.freezingRain,
      61: WeatherCondition.rain,
      63: WeatherCondition.rain,
      65: WeatherCondition.rain,
      66: WeatherCondition.freezingRain,
      67: WeatherCondition.freezingRain,
      71: WeatherCondition.snow,
      73: WeatherCondition.snow,
      75: WeatherCondition.snow,
      77: WeatherCondition.snow,
      80: WeatherCondition.showers,
      81: WeatherCondition.showers,
      82: WeatherCondition.showers,
      85: WeatherCondition.snow,
      86: WeatherCondition.snow,
      95: WeatherCondition.thunderstorm,
      96: WeatherCondition.thunderstorm,
      99: WeatherCondition.thunderstorm,
    };

    test('covers all 28 WMO codes documented by Open-Meteo', () {
      expect(documented, hasLength(28));
    });

    for (final MapEntry(key: code, value: condition) in documented.entries) {
      test('maps code $code to ${condition.name}', () {
        expect(WeatherCondition.fromWmoCode(code), condition);
        expect(condition, isNot(WeatherCondition.unknown));
      });
    }

    test('maps undocumented codes to unknown', () {
      for (final code in [-1, 4, 50, 100]) {
        expect(WeatherCondition.fromWmoCode(code), WeatherCondition.unknown);
      }
    });
  });
}
