// lib/data/models/weather_model.dart

import 'package:freezed_annotation/freezed_annotation.dart';

part 'weather_model.freezed.dart';
part 'weather_model.g.dart';

@freezed
class WeatherModel with _$WeatherModel {
  const factory WeatherModel({
    required String id,
    required double latitude,
    required double longitude,
    required String locationName,
    required CurrentWeather current,
    required List<HourlyForecast> hourly,
    required List<DailyForecast> daily,
    required DateTime fetchedAt,
  }) = _WeatherModel;

  factory WeatherModel.fromJson(Map<String, dynamic> json) =>
      _$WeatherModelFromJson(json);
}

@freezed
class CurrentWeather with _$CurrentWeather {
  const factory CurrentWeather({
    required double temperature,
    required double feelsLike,
    required int humidity,
    required double windSpeed,
    required String weatherMain,
    required String weatherDescription,
    required String weatherIcon,
    required double pressure,
    required double visibility,
    required double uvIndex,
    required DateTime sunrise,
    required DateTime sunset,
  }) = _CurrentWeather;

  factory CurrentWeather.fromJson(Map<String, dynamic> json) =>
      _$CurrentWeatherFromJson(json);
}

@freezed
class HourlyForecast with _$HourlyForecast {
  const factory HourlyForecast({
    required DateTime dateTime,
    required double temperature,
    required int humidity,
    required double windSpeed,
    required double precipitationProbability,
    required String weatherMain,
    required String weatherIcon,
  }) = _HourlyForecast;

  factory HourlyForecast.fromJson(Map<String, dynamic> json) =>
      _$HourlyForecastFromJson(json);
}

@freezed
class DailyForecast with _$DailyForecast {
  const factory DailyForecast({
    required DateTime date,
    required double tempMax,
    required double tempMin,
    required double tempDay,
    required int humidity,
    required double windSpeed,
    required double precipitationProbability,
    required String weatherMain,
    required String weatherIcon,
    required DateTime sunrise,
    required DateTime sunset,
  }) = _DailyForecast;

  factory DailyForecast.fromJson(Map<String, dynamic> json) =>
      _$DailyForecastFromJson(json);
}

@freezed
class SavedLocation with _$SavedLocation {
  const factory SavedLocation({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required bool isDefault,
    required DateTime addedAt,
  }) = _SavedLocation;

  factory SavedLocation.fromJson(Map<String, dynamic> json) =>
      _$SavedLocationFromJson(json);
}

@freezed
class WeatherAlert with _$WeatherAlert {
  const factory WeatherAlert({
    required String id,
    required String title,
    required String description,
    required String severity, // Critical, Important, Informational
    required DateTime startTime,
    required DateTime endTime,
    required double latitude,
    required double longitude,
  }) = _WeatherAlert;

  factory WeatherAlert.fromJson(Map<String, dynamic> json) =>
      _$WeatherAlertFromJson(json);
}

@freezed
class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    required String temperatureUnit, // Celsius or Fahrenheit
    required String windSpeedUnit, // m/s, km/h, mph
    required String pressureUnit, // mb, hPa, inHg
    required bool enableNotifications,
    required bool enableBackgroundUpdates,
    required int refreshIntervalMinutes,
    required bool darkMode,
    required String language,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}

@freezed
class ActivityRecommendation with _$ActivityRecommendation {
  const factory ActivityRecommendation({
    required String id,
    required String activity,
    required String recommendation,
    required double suitabilityScore, // 0-100
    required String reason,
    required DateTime recommendedTime,
  }) = _ActivityRecommendation;

  factory ActivityRecommendation.fromJson(Map<String, dynamic> json) =>
      _$ActivityRecommendationFromJson(json);
}
