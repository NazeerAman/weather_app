// lib/data/datasources/local_weather_datasource.dart

import 'package:hive/hive.dart';
import 'package:logger/logger.dart';
import '../models/weather_model.dart';

class LocalWeatherDatasource {
  static const String weatherBoxName = 'weather_cache';
  static const String locationsBoxName = 'saved_locations';
  static const String alertsBoxName = 'weather_alerts';
  static const String preferencesBoxName = 'user_preferences';

  final Logger _logger = Logger();

  /// Initialize Hive boxes
  Future<void> initializeBoxes() async {
    try {
      await Hive.openBox<Map>(weatherBoxName);
      await Hive.openBox<Map>(locationsBoxName);
      await Hive.openBox<Map>(alertsBoxName);
      await Hive.openBox<Map>(preferencesBoxName);
      _logger.i('Hive boxes initialized successfully');
    } catch (e) {
      _logger.e('Error initializing Hive boxes: $e');
      rethrow;
    }
  }

  /// Cache weather data locally
  Future<void> cacheWeatherData(WeatherModel weather) async {
    try {
      final box = Hive.box<Map>(weatherBoxName);
      final key = '${weather.latitude}_${weather.longitude}';
      await box.put(key, weather.toJson() as Map);
      _logger.d('Weather cached for location: $key');
    } catch (e) {
      _logger.e('Error caching weather data: $e');
    }
  }

  /// Retrieve cached weather data
  Future<WeatherModel?> getCachedWeather({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final box = Hive.box<Map>(weatherBoxName);
      final key = '${latitude}_${longitude}';
      final data = box.get(key);

      if (data != null) {
        final json = Map<String, dynamic>.from(data);
        return WeatherModel.fromJson(json);
      }
      return null;
    } catch (e) {
      _logger.e('Error retrieving cached weather: $e');
      return null;
    }
  }

  /// Save a location
  Future<void> saveLocation(SavedLocation location) async {
    try {
      final box = Hive.box<Map>(locationsBoxName);
      await box.put(location.id, location.toJson() as Map);
      _logger.d('Location saved: ${location.name}');
    } catch (e) {
      _logger.e('Error saving location: $e');
    }
  }

  /// Get all saved locations
  Future<List<SavedLocation>> getSavedLocations() async {
    try {
      final box = Hive.box<Map>(locationsBoxName);
      return box.values
          .map((data) => SavedLocation.fromJson(Map<String, dynamic>.from(data)))
          .toList();
    } catch (e) {
      _logger.e('Error retrieving saved locations: $e');
      return [];
    }
  }

  /// Delete a saved location
  Future<void> deleteLocation(String locationId) async {
    try {
      final box = Hive.box<Map>(locationsBoxName);
      await box.delete(locationId);
      _logger.d('Location deleted: $locationId');
    } catch (e) {
      _logger.e('Error deleting location: $e');
    }
  }

  /// Cache weather alerts
  Future<void> cacheAlerts(List<WeatherAlert> alerts) async {
    try {
      final box = Hive.box<Map>(alertsBoxName);
      await box.clear();
      for (final alert in alerts) {
        await box.put(alert.id, alert.toJson() as Map);
      }
      _logger.d('Cached ${alerts.length} weather alerts');
    } catch (e) {
      _logger.e('Error caching alerts: $e');
    }
  }

  /// Get cached alerts
  Future<List<WeatherAlert>> getCachedAlerts() async {
    try {
      final box = Hive.box<Map>(alertsBoxName);
      return box.values
          .map((data) => WeatherAlert.fromJson(Map<String, dynamic>.from(data)))
          .toList();
    } catch (e) {
      _logger.e('Error retrieving cached alerts: $e');
      return [];
    }
  }

  /// Save user preferences
  Future<void> savePreferences(UserPreferences preferences) async {
    try {
      final box = Hive.box<Map>(preferencesBoxName);
      await box.put('preferences', preferences.toJson() as Map);
      _logger.d('Preferences saved');
    } catch (e) {
      _logger.e('Error saving preferences: $e');
    }
  }

  /// Get user preferences
  Future<UserPreferences?> getPreferences() async {
    try {
      final box = Hive.box<Map>(preferencesBoxName);
      final data = box.get('preferences');
      if (data != null) {
        return UserPreferences.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (e) {
      _logger.e('Error retrieving preferences: $e');
      return null;
    }
  }

  /// Clear all cached data (for testing/debugging)
  Future<void> clearAllCache() async {
    try {
      await Hive.box<Map>(weatherBoxName).clear();
      await Hive.box<Map>(locationsBoxName).clear();
      await Hive.box<Map>(alertsBoxName).clear();
      _logger.d('All cache cleared');
    } catch (e) {
      _logger.e('Error clearing cache: $e');
    }
  }
}
