import 'package:flutter_test/flutter_test.dart';
import 'package:weatherwise/features/settings/domain/unit_conversion.dart';

void main() {
  test('celsiusToFahrenheit', () {
    expect(celsiusToFahrenheit(0), 32);
    expect(celsiusToFahrenheit(100), 212);
    expect(celsiusToFahrenheit(-40), -40);
    expect(celsiusToFahrenheit(21), closeTo(69.8, 1e-9));
  });

  test('kmhToMph', () {
    expect(kmhToMph(0), 0);
    expect(kmhToMph(1.609344), closeTo(1, 1e-9));
    expect(kmhToMph(100), closeTo(62.137, 1e-3));
  });

  group('celsiusToFahrenheit at known points', () {
    test('-40 is the same in both scales', () {
      expect(celsiusToFahrenheit(-40), -40);
    });

    test('body temperature', () {
      expect(celsiusToFahrenheit(37), closeTo(98.6, 1e-9));
    });

    test('negative and fractional values', () {
      expect(celsiusToFahrenheit(-10), 14);
      expect(celsiusToFahrenheit(-17.5), closeTo(0.5, 1e-9));
      expect(celsiusToFahrenheit(0.5), closeTo(32.9, 1e-9));
      expect(celsiusToFahrenheit(20.3), closeTo(68.54, 1e-9));
      expect(celsiusToFahrenheit(-0.5), closeTo(31.1, 1e-9));
    });

    test('rises with the temperature', () {
      const celsius = [-50.0, -40.0, -0.1, 0.0, 0.1, 21.0, 37.0, 100.0];
      final fahrenheit = celsius.map(celsiusToFahrenheit).toList();

      for (var i = 1; i < fahrenheit.length; i++) {
        expect(fahrenheit[i], greaterThan(fahrenheit[i - 1]));
      }
    });
  });

  group('kmhToMph at known points', () {
    test('negative values keep their sign', () {
      expect(kmhToMph(-1.609344), closeTo(-1, 1e-9));
    });

    test('a hundred km/h', () {
      expect(kmhToMph(100), closeTo(62.1371192, 1e-6));
    });

    test('the number gets smaller, as a mile is longer than a kilometre', () {
      expect(kmhToMph(50), lessThan(50));
      expect(kmhToMph(0.5), lessThan(0.5));
    });

    test('rises with the speed', () {
      const kmh = [0.0, 0.1, 1.0, 12.5, 40.0, 120.0];
      final mph = kmh.map(kmhToMph).toList();

      for (var i = 1; i < mph.length; i++) {
        expect(mph[i], greaterThan(mph[i - 1]));
      }
    });
  });
}
