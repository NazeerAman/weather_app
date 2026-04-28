// lib/data/datasources/weather_api_client.dart

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../core/constants/app_constants.dart';
import '../models/weather_model.dart';

class WeatherApiClient {
  final Dio _dio;
  final Logger _logger = Logger();

  WeatherApiClient(this._dio) {
    _setupDio();
  }

  void _setupDio() {
    _dio.options = BaseOptions(
      baseUrl: AppConstants.openWeatherMapBaseUrl,
      connectTimeout: AppConstants.networkTimeout,
      receiveTimeout: AppConstants.networkTimeout,
      contentType: Headers.jsonContentType,
    );

    // Add interceptors for logging and error handling
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _logger.d('🔵 Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.d('🟢 Response: ${response.statusCode} ${response.path}');
          return handler.next(response);
        },
        onError: (error, handler) {
          _logger.e('🔴 Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  /// Fetch current weather and forecast for a location
  Future<WeatherModel> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    required String locationName,
  }) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': AppConstants.openWeatherMapApiKey,
          'units': 'metric',
        },
      );

      final forecastResponse = await _dio.get(
        '/forecast',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': AppConstants.openWeatherMapApiKey,
          'units': 'metric',
        },
      );

      // Parse current weather
      final currentData = response.data as Map<String, dynamic>;
      final current = _parseCurrentWeather(currentData);

      // Parse forecasts
      final forecastData = forecastResponse.data as Map<String, dynamic>;
      final hourly = _parseHourlyForecast(forecastData);
      final daily = _parseDailyForecast(forecastData);

      return WeatherModel(
        id: '$latitude-$longitude',
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
        current: current,
        hourly: hourly,
        daily: daily,
        fetchedAt: DateTime.now(),
      );
    } on DioException catch (e) {
      _logger.e('DioException: ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Unexpected error: $e');
      rethrow;
    }
  }

  /// Fetch weather alerts for a location
  Future<List<WeatherAlert>> getWeatherAlerts({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        '/alerts',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': AppConstants.openWeatherMapApiKey,
        },
      );

      final alerts = (response.data['alerts'] as List? ?? [])
          .map((alert) => _parseWeatherAlert(alert as Map<String, dynamic>))
          .toList();

      return alerts;
    } catch (e) {
      _logger.e('Failed to fetch alerts: $e');
      return [];
    }
  }

  // ===== Private Helper Methods =====

  CurrentWeather _parseCurrentWeather(Map<String, dynamic> data) {
    final weather = (data['weather'] as List).first as Map<String, dynamic>;
    final main = data['main'] as Map<String, dynamic>;
    final sys = data['sys'] as Map<String, dynamic>;
    final wind = data['wind'] as Map<String, dynamic>;

    return CurrentWeather(
      temperature: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: (main['humidity'] as num).toInt(),
      windSpeed: (wind['speed'] as num).toDouble(),
      weatherMain: weather['main'] as String,
      weatherDescription: weather['description'] as String,
      weatherIcon: weather['icon'] as String,
      pressure: (main['pressure'] as num).toDouble(),
      visibility: ((data['visibility'] as num?) ?? 10000).toDouble(),
      uvIndex: 0, // OpenWeatherMap free tier doesn't include UV index
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        (sys['sunrise'] as num).toInt() * 1000,
      ),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        (sys['sunset'] as num).toInt() * 1000,
      ),
    );
  }

  List<HourlyForecast> _parseHourlyForecast(Map<String, dynamic> data) {
    final list = (data['list'] as List).cast<Map<String, dynamic>>();
    return list.take(24).map((item) {
      final weather = (item['weather'] as List).first as Map<String, dynamic>;
      final main = item['main'] as Map<String, dynamic>;
      final wind = item['wind'] as Map<String, dynamic>;
      final clouds = item['clouds'] as Map<String, dynamic>;

      return HourlyForecast(
        dateTime: DateTime.fromMillisecondsSinceEpoch(
          (item['dt'] as num).toInt() * 1000,
        ),
        temperature: (main['temp'] as num).toDouble(),
        humidity: (main['humidity'] as num).toInt(),
        windSpeed: (wind['speed'] as num).toDouble(),
        precipitationProbability: ((item['pop'] as num?) ?? 0).toDouble() * 100,
        weatherMain: weather['main'] as String,
        weatherIcon: weather['icon'] as String,
      );
    }).toList();
  }

  List<DailyForecast> _parseDailyForecast(Map<String, dynamic> data) {
    final Map<String, Map<String, dynamic>> dailyMap = {};

    final list = (data['list'] as List).cast<Map<String, dynamic>>();

    for (final item in list) {
      final dt = DateTime.fromMillisecondsSinceEpoch(
        (item['dt'] as num).toInt() * 1000,
      );
      final dateKey = '${dt.year}-${dt.month}-${dt.day}';

      if (!dailyMap.containsKey(dateKey)) {
        dailyMap[dateKey] = {
          'date': dt,
          'temps': [],
          'humidity': [],
          'windSpeed': [],
          'pop': 0.0,
          'weather': {},
          'sunrise': DateTime.now(),
          'sunset': DateTime.now(),
        };
      }

      final main = item['main'] as Map<String, dynamic>;
      final weather = (item['weather'] as List).first as Map<String, dynamic>;
      final wind = item['wind'] as Map<String, dynamic>;

      (dailyMap[dateKey]!['temps'] as List).add(main['temp']);
      (dailyMap[dateKey]!['humidity'] as List).add(main['humidity']);
      (dailyMap[dateKey]!['windSpeed'] as List).add(wind['speed']);
      dailyMap[dateKey]!['pop'] = math.max(
        dailyMap[dateKey]!['pop'] as double,
        ((item['pop'] as num?) ?? 0).toDouble(),
      );
      dailyMap[dateKey]!['weather'] = weather;
    }

    return dailyMap.entries
        .take(AppConstants.forecastDaysCount)
        .map((entry) {
      final data = entry.value;
      final temps = (data['temps'] as List).cast<num>();
      final humidity = (data['humidity'] as List).cast<num>();
      final windSpeed = (data['windSpeed'] as List).cast<num>();
      final weather = data['weather'] as Map<String, dynamic>;

      return DailyForecast(
        date: data['date'] as DateTime,
        tempMax: temps.map((t) => t.toDouble()).reduce((a, b) => a > b ? a : b),
        tempMin: temps.map((t) => t.toDouble()).reduce((a, b) => a < b ? a : b),
        tempDay: temps.map((t) => t.toDouble()).reduce((a, b) => a + b) / temps.length,
        humidity: (humidity.reduce((a, b) => a + b) / humidity.length).toInt(),
        windSpeed: windSpeed.map((w) => w.toDouble()).reduce((a, b) => a + b) / windSpeed.length,
        precipitationProbability: (data['pop'] as double) * 100,
        weatherMain: weather['main'] as String,
        weatherIcon: weather['icon'] as String,
        sunrise: data['sunrise'] as DateTime,
        sunset: data['sunset'] as DateTime,
      );
    }).toList();
  }

  WeatherAlert _parseWeatherAlert(Map<String, dynamic> data) {
    return WeatherAlert(
      id: data['event'] as String,
      title: data['event'] as String,
      description: data['description'] as String,
      severity: _mapAlertSeverity(data['event'] as String),
      startTime: DateTime.fromMillisecondsSinceEpoch(
        (data['start'] as num).toInt() * 1000,
      ),
      endTime: DateTime.fromMillisecondsSinceEpoch(
        (data['end'] as num).toInt() * 1000,
      ),
      latitude: 0,
      longitude: 0,
    );
  }

  String _mapAlertSeverity(String event) {
    final high = ['tornado', 'hurricane', 'typhoon', 'severe thunderstorm'];
    final medium = ['winter storm', 'heavy rain', 'flooding'];
    
    if (high.any((e) => event.toLowerCase().contains(e))) {
      return 'Critical';
    } else if (medium.any((e) => event.toLowerCase().contains(e))) {
      return 'Important';
    }
    return 'Informational';
  }
}

import 'dart:math' as math;
