import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weatherwise/features/weather/data/open_meteo_weather_repository.dart';
import 'package:weatherwise/features/weather/data/weather_api.dart';
import 'package:weatherwise/features/weather/domain/weather_repository.dart';

part 'weather_providers.g.dart';

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
}

@Riverpod(keepAlive: true)
WeatherApi weatherApi(Ref ref) => WeatherApi(ref.watch(dioProvider));

@Riverpod(keepAlive: true)
WeatherRepository weatherRepository(Ref ref) =>
    OpenMeteoWeatherRepository(ref.watch(weatherApiProvider));
