# API Integration Guide

## Overview

The Weather Intelligence app uses the **OpenWeather One Call API 2.5** for comprehensive weather data. This guide explains the current integration and how to extend it.

---

## Current API Integration

### OpenWeather One Call 2.5

**Base URL:** `https://api.openweathermap.org`

**Endpoints Used:**

#### 1. One Call (Main Weather Endpoint)
```
GET /data/3.0/onecall

Parameters:
  lat (float) - Latitude
  lon (float) - Longitude
  units (string) - metric|imperial|standard (default: standard/Kelvin)
  lang (string) - Language code (default: en)
  appid (string) - Your API key

Returns:
  {
    "coord": { "lon": -122.4194, "lat": 37.7749 },
    "current": { ... current weather ... },
    "hourly": [ ... 48+ hourly forecasts ... ],
    "daily": [ ... 7+ daily forecasts ... ],
    "alerts": [ ... severe weather alerts ... ]
  }
```

#### 2. Reverse Geocoding
```
GET /geo/1.0/reverse

Parameters:
  lat (float) - Latitude
  lon (float) - Longitude
  appid (string) - Your API key

Returns:
  [
    {
      "name": "San Francisco",
      "lat": 37.7749,
      "lon": -122.4194,
      "country": "US",
      "state": "California"
    }
  ]
```

#### 3. Forward Geocoding (City Search)
```
GET /geo/1.0/direct

Parameters:
  q (string) - City name or coordinates
  appid (string) - Your API key
  limit (int) - Maximum results (default: 5)

Returns:
  [
    {
      "name": "San Francisco",
      "lat": 37.7749,
      "lon": -122.4194,
      "country": "US",
      "state": "California"
    }
  ]
```

---

## Code Structure

### WeatherApiService (`lib/data/services/weather_api_service.dart`)

```dart
class WeatherApiService {
  final Dio _dio;
  
  // Main method - get weather and forecast
  Future<WeatherResponse> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    String units = 'metric',
    String language = 'en',
  })
  
  // Reverse geocoding - get address from coordinates
  Future<LocationData> getLocationByCoordinates({
    required double latitude,
    required double longitude,
  })
  
  // Forward geocoding - search locations
  Future<List<LocationData>> searchLocationByName(String query)
  
  // Validate API key
  Future<bool> isApiKeyValid()
}
```

---

## Data Models

### WeatherResponse
Main container for all weather data
```dart
WeatherResponse {
  double latitude
  double longitude
  String timezone
  CurrentWeather current
  List<HourlyWeather> hourly
  List<DailyWeather> daily
  LocationData location
}
```

### CurrentWeather
Current conditions
```dart
CurrentWeather {
  int timestamp
  double temperature (Kelvin)
  double feelsLike
  int humidity (0-100)
  double pressure (hPa)
  double windSpeed (m/s)
  int windDegree (0-360)
  double visibility (meters)
  double cloudiness (0-100)
  double uvIndex
  String description
  String mainCondition
  String iconCode
  double rainfall (mm)
  double dewPoint (Kelvin)
}
```

### HourlyWeather
Hourly forecast data
```dart
HourlyWeather {
  int timestamp
  double temperature (Kelvin)
  int humidity
  double windSpeed
  double precipitationProbability
  double rainfall
  String mainCondition
  // ... other fields
}
```

### DailyWeather
Daily forecast data
```dart
DailyWeather {
  int timestamp
  double minTemp (Kelvin)
  double maxTemp (Kelvin)
  int humidity
  double windSpeed
  double rainfall
  int sunrise (timestamp)
  int sunset (timestamp)
  double uvIndex
  // ... other fields
}
```

---

## How to Add Another API

### Example: Adding AccuWeather

#### 1. Create a new service
```dart
// lib/data/services/accuweather_api_service.dart

class AccuWeatherApiService {
  final Dio _dio;
  static const String baseUrl = 'https://api.accuweather.com';
  
  Future<WeatherResponse> getWeather({
    required String locationKey,
  }) async {
    final response = await _dio.get(
      '/forecasts/v1/current',
      queryParameters: {
        'locationkey': locationKey,
        'apikey': apiKey,
        'details': true,
      }
    );
    
    // Convert AccuWeather response to WeatherResponse
    return WeatherResponse.fromJson(_convertAccuWeatherData(response.data));
  }
  
  WeatherResponse _convertAccuWeatherData(Map data) {
    // Convert API response format to your WeatherResponse
    // ...
  }
}
```

#### 2. Create a provider
```dart
// lib/presentation/providers/weather_providers.dart

final accuweatherServiceProvider = Provider((ref) {
  return AccuWeatherApiService(dio: ref.watch(dioProvider));
});
```

#### 3. Add to repository
```dart
// lib/data/repositories/weather_repository.dart

class WeatherRepository {
  final WeatherApiService _apiService;
  final AccuWeatherApiService _accuweatherService;
  
  Future<WeatherResponse> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    WeatherProvider provider = WeatherProvider.openweather,
  }) async {
    try {
      switch (provider) {
        case WeatherProvider.openweather:
          return await _apiService.getWeatherByCoordinates(
            latitude: latitude,
            longitude: longitude,
          );
        case WeatherProvider.accuweather:
          return await _accuweatherService.getWeather(
            locationKey: locationKey,
          );
      }
    } catch (e) {
      // Fallback to cached data
    }
  }
}
```

---

## Common Data Conversions

### Temperature
OpenWeather returns Kelvin by default:
```dart
// Kelvin to Celsius
double celsius = temperature - 273.15;

// Kelvin to Fahrenheit
double fahrenheit = (temperature - 273.15) * 9/5 + 32;

// Or use the utility:
TemperatureUtils.kelvinToCelsius(temperature)
TemperatureUtils.kelvinToFahrenheit(temperature)
```

### Wind Speed
OpenWeather returns meters/second:
```dart
// m/s to km/h
double kmh = mps * 3.6;

// m/s to mph
double mph = mps * 2.237;

// Or use the utility:
WindSpeedUtils.meterPerSecondToKmh(windSpeed)
WindSpeedUtils.meterPerSecondToMph(windSpeed)
```

### Pressure
OpenWeather returns hectopascals (hPa):
```dart
// hPa to mmHg
double mmhg = hpa * 0.75006;

// Or use the utility:
PressureUtils.hpaToMmhg(pressure)
```

---

## Error Handling

### Current Strategy
```dart
// lib/data/services/weather_api_service.dart

Future<WeatherResponse> getWeatherByCoordinates(...) async {
  try {
    final response = await _dio.get('/data/3.0/onecall', ...);
    if (response.statusCode == 200) {
      return WeatherResponse.fromJson(response.data);
    } else {
      throw Exception('Failed to load: ${response.statusCode}');
    }
  } on DioException catch (e) {
    _logger.e('DioException: ${e.message}');
    throw Exception('Network error: ${e.message}');
  } catch (e) {
    _logger.e('Unexpected error: $e');
    throw Exception('Error: $e');
  }
}
```

### Implement Fallback
```dart
// lib/data/repositories/weather_repository.dart

Future<WeatherResponse> getWeatherByCoordinates(...) async {
  try {
    // Try to fetch from API
    final weather = await _apiService.getWeatherByCoordinates(...);
    
    // Cache the result
    await _storageService.cacheWeather(key: cacheKey, weather: weather);
    
    return weather;
  } catch (e) {
    _logger.e('Primary API failed, trying cache');
    
    // Fallback to cached data
    final cachedData = _storageService.getCachedWeather(cacheKey);
    if (cachedData != null) {
      return WeatherResponse.fromJson(cachedData['weather']);
    }
    
    // No cache available, rethrow error
    rethrow;
  }
}
```

---

## Caching Strategy

### Current Implementation
```dart
// 30-minute cache TTL
const Duration cacheTTL = Duration(minutes: 30);

// Check cache before API call
final cachedData = _storageService.getCachedWeather(cacheKey);
if (cachedData != null) {
  final cachedAt = DateTime.parse(cachedData['cachedAt']);
  final age = DateTime.now().difference(cachedAt).inMinutes;
  
  if (age < 30) {
    return WeatherResponse.fromJson(cachedData['weather']);
  }
}

// Cache miss, fetch from API
final weather = await _apiService.getWeatherByCoordinates(...);
await _storageService.cacheWeather(key: cacheKey, weather: weather);
```

### Storage Keys
```dart
// Pattern: weather_{latitude}_{longitude}
final cacheKey = 'weather_37.7749_-122.4194';
```

---

## Rate Limiting & Optimization

### OpenWeather Free Tier Limits
- **Calls per minute:** 60
- **Calls per day:** 1,000
- **Concurrent requests:** Unlimited

### Optimization Tips

#### 1. Implement Request Debouncing
```dart
class LocationSearchNotifier extends StateNotifier<String> {
  Timer? _debounce;
  
  void search(String query) {
    _debounce?.cancel();
    
    _debounce = Timer(const Duration(milliseconds: 500), () {
      // Actually call API
      ref.read(locationSearchProvider(query));
    });
  }
}
```

#### 2. Batch Requests
```dart
// Instead of requesting each location separately
// Combine into single request when possible
```

#### 3. Cache Strategically
```dart
// Cache last 10 locations
static const int maxCacheEntries = 100;

// 30-minute TTL
static const int cacheDurationMinutes = 30;
```

#### 4. Progressive Loading
```dart
// Load current weather first
// Load hourly/daily in background
// Update UI as data arrives
```

---

## Testing API Integration

### Unit Tests
```dart
test('parseWeatherResponse returns valid WeatherResponse', () {
  final json = {
    'lat': 37.7749,
    'lon': -122.4194,
    // ... other fields
  };
  
  final weather = WeatherResponse.fromJson(json);
  
  expect(weather.latitude, 37.7749);
  expect(weather.longitude, -122.4194);
});

test('Temperature conversion is accurate', () {
  expect(TemperatureUtils.kelvinToCelsius(273.15), closeTo(0.0, 0.01));
});
```

### Mock Testing
```dart
class MockWeatherApiService extends Mock implements WeatherApiService {}

test('getWeather uses cache when available', () async {
  final mockService = MockWeatherApiService();
  
  when(mockService.getWeatherByCoordinates(...))
    .thenAnswer((_) async => mockWeather);
  
  // Test your repository or provider
});
```

---

## Switching APIs

To switch from OpenWeather to another API:

1. **Create new service** with same interface
2. **Update provider** to use new service
3. **Convert response** to WeatherResponse format
4. **Test thoroughly** with cached data

No other code needs to change due to the repository pattern!

---

## API Monitoring

### Check API Status
```bash
# Test your API key
curl "https://api.openweathermap.org/data/3.0/onecall?lat=37.7749&lon=-122.4194&appid=YOUR_KEY"
```

### Monitor in App
```dart
// Enable debug logging
flutter run -v

// Watch API calls in Dio interceptors
// Check weatherApiService.dart interceptor
```

### Log API Performance
```dart
final startTime = DateTime.now();
final weather = await _apiService.getWeatherByCoordinates(...);
final duration = DateTime.now().difference(startTime);

_logger.d('API call took ${duration.inMilliseconds}ms');
```

---

## Advanced: Implementing Multi-Source Weather

```dart
enum WeatherSource { openweather, accuweather, weatherapi }

class MultiSourceWeatherRepository {
  final Map<WeatherSource, WeatherApiService> _services;
  
  Future<WeatherResponse> getWeather({
    required double latitude,
    required double longitude,
    List<WeatherSource> sources = const [
      WeatherSource.openweather,
      WeatherSource.accuweather,
    ],
  }) async {
    Exception? lastError;
    
    // Try each source in order
    for (final source in sources) {
      try {
        return await _services[source]!.getWeatherByCoordinates(
          latitude: latitude,
          longitude: longitude,
        );
      } catch (e) {
        lastError = Exception('$source failed: $e');
        _logger.w('$source failed, trying next source');
        continue;
      }
    }
    
    // All sources failed
    throw lastError ?? Exception('All weather sources failed');
  }
}
```

---

## Resources

- **OpenWeather API Docs**: https://openweathermap.org/api
- **Dio Documentation**: https://pub.dev/packages/dio
- **JSON Serialization**: https://flutter.dev/docs/development/data-and-backend/json
- **Network Best Practices**: https://flutter.dev/docs/cookbook/networking

---

**Happy integrating! 🌡️**
