// lib/presentation/providers/weather_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/constants/app_constants.dart';
import '../../data/datasources/local_weather_datasource.dart';
import '../../data/datasources/weather_api_client.dart';
import '../../data/models/weather_model.dart';
import '../../data/repositories/weather_repository.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';

// ===== Service Providers =====

final dioProvider = Provider<Dio>((ref) {
  return Dio();
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

// ===== Data Source Providers =====

final weatherApiClientProvider = Provider<WeatherApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  return WeatherApiClient(dio);
});

final localWeatherDatasourceProvider =
    Provider<LocalWeatherDatasource>((ref) {
  return LocalWeatherDatasource();
});

// ===== Repository Providers =====

final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  final apiClient = ref.watch(weatherApiClientProvider);
  final localDatasource = ref.watch(localWeatherDatasourceProvider);
  return WeatherRepository(
    apiClient: apiClient,
    localDatasource: localDatasource,
  );
});

// ===== State Providers =====

final currentLocationProvider =
    FutureProvider<Position?>((ref) async {
  final locationService = ref.watch(locationServiceProvider);
  return locationService.getCurrentLocation();
});

final selectedLocationProvider =
    StateProvider<SavedLocation?>((ref) {
  return null;
});

final weatherProvider = FutureProvider.family<WeatherModel, SavedLocation?>(
  (ref, location) async {
    final repository = ref.watch(weatherRepositoryProvider);
    
    if (location == null) {
      throw Exception('No location selected');
    }

    return repository.getWeatherByCoordinates(
      latitude: location.latitude,
      longitude: location.longitude,
      locationName: location.name,
    );
  },
);

final weatherAlertsProvider =
    FutureProvider.family<List<WeatherAlert>, SavedLocation?>(
  (ref, location) async {
    final repository = ref.watch(weatherRepositoryProvider);
    
    if (location == null) {
      return [];
    }

    return repository.getWeatherAlerts(
      latitude: location.latitude,
      longitude: location.longitude,
    );
  },
);

final savedLocationsProvider =
    FutureProvider<List<SavedLocation>>((ref) async {
  final repository = ref.watch(weatherRepositoryProvider);
  return repository.getSavedLocations();
});

final userPreferencesProvider =
    FutureProvider<UserPreferences?>((ref) async {
  final repository = ref.watch(weatherRepositoryProvider);
  return repository.getPreferences();
});

// ===== Helper Providers =====

final isLoadingProvider = StateProvider<bool>((ref) {
  return false;
});

final errorMessageProvider = StateProvider<String?>((ref) {
  return null;
});

// ===== Actions =====

final saveLocationProvider =
    FutureProvider.family<void, SavedLocation>((ref, location) async {
  final repository = ref.watch(weatherRepositoryProvider);
  await repository.saveLocation(location);
  ref.refresh(savedLocationsProvider);
});

final deleteLocationProvider =
    FutureProvider.family<void, String>((ref, locationId) async {
  final repository = ref.watch(weatherRepositoryProvider);
  await repository.deleteLocation(locationId);
  ref.refresh(savedLocationsProvider);
});

final savePreferencesProvider =
    FutureProvider.family<void, UserPreferences>((ref, preferences) async {
  final repository = ref.watch(weatherRepositoryProvider);
  await repository.savePreferences(preferences);
});

final refreshWeatherProvider =
    FutureProvider.family<WeatherModel, SavedLocation?>((ref, location) async {
  final repository = ref.watch(weatherRepositoryProvider);
  
  if (location == null) {
    throw Exception('No location selected');
  }

  return repository.getWeatherByCoordinates(
    latitude: location.latitude,
    longitude: location.longitude,
    locationName: location.name,
    forceRefresh: true,
  );
});
