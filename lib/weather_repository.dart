// lib/data/repositories/weather_repository.dart

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../datasources/local_weather_datasource.dart';
import '../datasources/weather_api_client.dart';
import '../models/weather_model.dart';

class WeatherRepository {
  final WeatherApiClient _apiClient;
  final LocalWeatherDatasource _localDatasource;
  final Logger _logger = Logger();

  WeatherRepository({
    required WeatherApiClient apiClient,
    required LocalWeatherDatasource localDatasource,
  })  : _apiClient = apiClient,
        _localDatasource = localDatasource;

  /// Fetch weather with fallback to cache
  Future<WeatherModel> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    required String locationName,
    bool forceRefresh = false,
  }) async {
    try {
      if (!forceRefresh) {
        final cached = await _localDatasource.getCachedWeather(
          latitude: latitude,
          longitude: longitude,
        );
        if (cached != null && _isCacheValid(cached)) {
          _logger.d('Returning cached weather for $locationName');
          return cached;
        }
      }

      final weather = await _apiClient.getWeatherByCoordinates(
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
      );

      await _localDatasource.cacheWeatherData(weather);
      return weather;
    } on DioException catch (e) {
      _logger.w('Failed to fetch fresh weather, trying cache: ${e.message}');
      final cached = await _localDatasource.getCachedWeather(
        latitude: latitude,
        longitude: longitude,
      );
      if (cached != null) {
        return cached;
      }
      rethrow;
    } catch (e) {
      _logger.e('Error fetching weather: $e');
      rethrow;
    }
  }

  /// Get weather alerts
  Future<List<WeatherAlert>> getWeatherAlerts({
    required double latitude,
    required double longitude,
    bool forceRefresh = false,
  }) async {
    try {
      if (!forceRefresh) {
        final cached = await _localDatasource.getCachedAlerts();
        if (cached.isNotEmpty) {
          _logger.d('Returning cached alerts');
          return cached;
        }
      }

      final alerts = await _apiClient.getWeatherAlerts(
        latitude: latitude,
        longitude: longitude,
      );

      await _localDatasource.cacheAlerts(alerts);
      return alerts;
    } catch (e) {
      _logger.e('Error fetching alerts: $e');
      final cached = await _localDatasource.getCachedAlerts();
      return cached;
    }
  }

  /// Save a location
  Future<void> saveLocation(SavedLocation location) async {
    try {
      await _localDatasource.saveLocation(location);
    } catch (e) {
      _logger.e('Error saving location: $e');
      rethrow;
    }
  }

  /// Get all saved locations
  Future<List<SavedLocation>> getSavedLocations() async {
    try {
      return await _localDatasource.getSavedLocations();
    } catch (e) {
      _logger.e('Error getting saved locations: $e');
      rethrow;
    }
  }

  /// Delete a saved location
  Future<void> deleteLocation(String locationId) async {
    try {
      await _localDatasource.deleteLocation(locationId);
    } catch (e) {
      _logger.e('Error deleting location: $e');
      rethrow;
    }
  }

  /// Save user preferences
  Future<void> savePreferences(UserPreferences preferences) async {
    try {
      await _localDatasource.savePreferences(preferences);
    } catch (e) {
      _logger.e('Error saving preferences: $e');
      rethrow;
    }
  }

  /// Get user preferences
  Future<UserPreferences?> getPreferences() async {
    try {
      return await _localDatasource.getPreferences();
    } catch (e) {
      _logger.e('Error getting preferences: $e');
      return null;
    }
  }

  /// Check if cache is valid
  bool _isCacheValid(WeatherModel weather) {
    final now = DateTime.now();
    final age = now.difference(weather.fetchedAt);
    return age.inMinutes < 30; // Cache valid for 30 minutes
  }
}
