# Weather Intelligence App - Implementation Guide

## Overview

This document provides a complete guide to the Weather Intelligence Flutter application architecture, implementation details, and best practices.

---

## Architecture Layers

### 1. Data Layer (`lib/data/`)

#### Responsibility
- External API communication
- Local data persistence
- Data transformation and caching

#### Components

**API Client** (`weather_api_client.dart`)
- Handles OpenWeatherMap API calls
- Implements retry logic
- Parses JSON responses
- Logs all requests/responses

```dart
// Usage
final weather = await apiClient.getWeatherByCoordinates(
  latitude: 24.8607,
  longitude: 67.0011,
  locationName: 'Karachi',
);
```

**Local Data Source** (`local_weather_datasource.dart`)
- Manages Hive database operations
- Handles caching logic
- Persists user preferences
- Manages saved locations

```dart
// Caching example
await localDatasource.cacheWeatherData(weather);
final cached = await localDatasource.getCachedWeather(
  latitude: latitude,
  longitude: longitude,
);
```

**Models** (`weather_model.dart`)
- Freezed immutable data classes
- JSON serialization/deserialization
- Type-safe data handling

```dart
// Generated from freezed annotation
final weather = WeatherModel.fromJson(jsonData);
final json = weather.toJson();
```

**Repository** (`weather_repository.dart`)
- Abstraction layer over data sources
- Implements cache-first strategy
- Handles fallback mechanisms
- Business logic for data flow

```dart
// Repository pattern
final weather = await repository.getWeatherByCoordinates(
  latitude: latitude,
  longitude: longitude,
  locationName: locationName,
  forceRefresh: false, // Use cache if available
);
```

### 2. Domain Layer (`lib/domain/`)

#### Responsibility
- Business logic and use cases
- Entity definitions
- Repository interfaces

#### Future Expansion
```dart
// Example use case structure (for Phase 2+)
class GetWeatherUseCase {
  final WeatherRepository repository;
  
  Future<WeatherModel> call({
    required double latitude,
    required double longitude,
  }) {
    return repository.getWeatherByCoordinates(
      latitude: latitude,
      longitude: longitude,
      locationName: 'Location',
    );
  }
}
```

### 3. Presentation Layer (`lib/presentation/`)

#### Responsibility
- UI rendering
- User interactions
- State management integration

#### Screens

**HomeScreen**
- Displays current weather
- Shows hourly and daily forecasts
- Displays weather alerts
- Implements pull-to-refresh

**SettingsScreen**
- User preferences management
- Temperature/wind unit selection
- Notification settings
- Language selection

**LocationsScreen**
- Add/remove saved locations
- Select active location
- View location coordinates

#### Widgets

**Weather Widgets**
- `WeatherDetailsSection`: Displays humidity, wind speed, pressure
- `SunriseSunsetCard`: Sunrise/sunset times and daylight duration
- `AirQualityCard`: Air quality index display

**Forecast Widgets**
- `HourlyForecastSection`: 24-hour forecast cards
- `DailyForecastSection`: 10-day forecast list
- `TemperatureChart`: Line chart visualization

**Loading Widgets**
- `LoadingShimmer`: Animated loading states
- `EmptyStateWidget`: Empty data states
- `ErrorWidgetCustom`: Error display
- `WeatherIconWidget`: Weather condition icons

### 4. Services Layer (`lib/services/`)

#### Responsibility
- Device services integration
- Background operations
- System notifications

#### LocationService
```dart
// Get current location
final position = await locationService.getCurrentLocation();

// Reverse geocoding
final address = await locationService.getAddressFromCoordinates(
  latitude: 24.8607,
  longitude: 67.0011,
);

// Location stream
locationService.getLocationStream().listen((position) {
  // Handle location update
});
```

#### NotificationService
```dart
// Show critical alert
await notificationService.showCriticalAlert(alert: alert);

// Show weather update
await notificationService.showWeatherUpdate(
  title: 'Temperature Update',
  body: 'Current: 28°C',
);
```

---

## State Management with Riverpod

### Provider Types

#### 1. Synchronous Providers
```dart
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});
```

#### 2. Asynchronous Providers
```dart
final weatherProvider = FutureProvider.family<WeatherModel, SavedLocation?>(
  (ref, location) async {
    final repository = ref.watch(weatherRepositoryProvider);
    return repository.getWeatherByCoordinates(...);
  },
);
```

#### 3. State Providers
```dart
final selectedLocationProvider = StateProvider<SavedLocation?>((ref) {
  return null;
});
```

#### 4. Computed Providers
```dart
final isLoadingProvider = StateProvider<bool>((ref) {
  return false;
});
```

### Usage in Widgets

#### Reading State
```dart
// Watch provider (rebuilds on change)
final weather = ref.watch(weatherProvider(location));

// Get value directly
final location = ref.read(selectedLocationProvider);
```

#### Updating State
```dart
// Update state provider
ref.read(selectedLocationProvider.notifier).state = newLocation;

// Refresh provider
ref.refresh(weatherProvider(location));
```

#### Watching Multiple Providers
```dart
final weather = ref.watch(weatherProvider(location));
final alerts = ref.watch(weatherAlertsProvider(location));
final saved = ref.watch(savedLocationsProvider);
```

---

## Data Caching Strategy

### Cache Duration
- **Weather Data**: 30 minutes
- **Locations**: Persistent
- **User Preferences**: Persistent
- **Alerts**: Updated on refresh

### Cache Invalidation
```dart
// Manual refresh (force API call)
await ref.refresh(refreshWeatherProvider(location));

// Automatic invalidation after 30 minutes
bool _isCacheValid(WeatherModel weather) {
  final age = DateTime.now().difference(weather.fetchedAt);
  return age.inMinutes < 30;
}
```

### Offline Fallback
```dart
try {
  // Attempt fresh data
  final weather = await apiClient.getWeatherByCoordinates(...);
  await localDatasource.cacheWeatherData(weather);
  return weather;
} catch (e) {
  // Fallback to cache
  return await localDatasource.getCachedWeather(...);
}
```

---

## Error Handling

### Network Error Handling
```dart
on DioException catch (e) {
  if (e.type == DioExceptionType.connectionTimeout) {
    // Handle timeout
  } else if (e.type == DioExceptionType.badResponse) {
    // Handle 4xx/5xx errors
  }
}
```

### User-Friendly Error Messages
```dart
final errorMessage = _mapErrorToUserMessage(error);
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(errorMessage)),
);
```

### Logging
```dart
_logger.d('Debug message');     // Debug
_logger.i('Info message');       // Info
_logger.w('Warning message');    // Warning
_logger.e('Error message');      // Error
```

---

## API Integration Guide

### OpenWeatherMap Setup

1. **Get API Key**
   - Visit: https://openweathermap.org/api
   - Sign up for free tier
   - Copy API key

2. **Add to Project**
   ```dart
   // lib/core/constants/app_constants.dart
   static const String openWeatherMapApiKey = 'your_key_here';
   ```

3. **API Endpoints Used**
   ```
   Current Weather: /weather?lat={lat}&lon={lon}&appid={key}&units=metric
   Forecast: /forecast?lat={lat}&lon={lon}&appid={key}&units=metric
   Alerts: /alerts?lat={lat}&lon={lon}&appid={key}
   ```

### Response Parsing

```dart
// Current weather response structure
{
  "main": {
    "temp": 28.5,
    "feels_like": 30.2,
    "humidity": 65,
    "pressure": 1013
  },
  "weather": [{
    "main": "Clouds",
    "description": "overcast clouds",
    "icon": "04d"
  }],
  "wind": {
    "speed": 4.5
  }
}
```

---

## Notification System

### Notification Types

1. **Critical Alerts** (High Priority)
   - Severe weather warnings
   - Tornado warnings
   - Hurricane alerts

2. **Weather Updates** (Normal Priority)
   - Temperature changes
   - Precipitation alerts
   - Weather trend changes

3. **Informational** (Low Priority)
   - Tips and suggestions
   - Activity recommendations

### Implementation

```dart
// Android notification channels (auto-created)
- critical_alerts: Max priority
- weather_updates: Default priority
- informational: Low priority

// Show notification
await notificationService.showCriticalAlert(alert: alert);
```

---

## Location Management

### Permission Handling

```dart
final permission = await Geolocator.checkPermission();

if (permission == LocationPermission.denied) {
  final result = await Geolocator.requestPermission();
}

if (permission == LocationPermission.deniedForever) {
  await Geolocator.openLocationSettings();
}
```

### Location Types

1. **Current Location**
   - Device's real-time GPS location
   - Updates in background

2. **Saved Locations**
   - User-defined locations
   - Stored in Hive database

3. **Default Location**
   - Fallback location (Karachi by default)
   - Used if no permission

---

## Performance Optimization Tips

### 1. Widget Building
```dart
// ❌ Avoid rebuilding entire tree
return Consumer(
  builder: (context, ref, child) {
    return Text(ref.watch(weatherProvider).toString());
  },
);

// ✅ Use specific provider watching
final weather = ref.watch(weatherProvider);
```

### 2. List Rendering
```dart
// ✅ Use ListView.builder for large lists
ListView.builder(
  itemCount: forecasts.length,
  itemBuilder: (context, index) => ForecastCard(forecasts[index]),
)
```

### 3. Image Caching
```dart
// ✅ Use cached_network_image
CachedNetworkImage(
  imageUrl: 'https://openweathermap.org/img/wn/$iconCode@2x.png',
  cacheManager: customCacheManager,
)
```

### 4. Debouncing API Calls
```dart
// Implement debounce for search
Future<void> _onSearchChanged(String query) async {
  _searchDebounce?.cancel();
  _searchDebounce = Timer(const Duration(milliseconds: 500), () {
    // Make API call
  });
}
```

---

## Testing Strategy

### Unit Tests
```dart
// Test data models
test('WeatherModel fromJson parses correctly', () {
  final json = {...};
  final model = WeatherModel.fromJson(json);
  expect(model.temperature, 28.5);
});

// Test repository
test('Repository returns cached data', () async {
  final weather = await repository.getWeatherByCoordinates(
    latitude: 24.8607,
    longitude: 67.0011,
    locationName: 'Karachi',
  );
  expect(weather, isNotNull);
});
```

### Widget Tests
```dart
// Test UI rendering
testWidgets('HomeScreen renders weather card', (tester) async {
  await tester.pumpWidget(const MyApp());
  expect(find.byType(CurrentWeatherCard), findsOneWidget);
});
```

### Integration Tests
```dart
// Test full user flows
testWidgets('User can add and select location', (tester) async {
  // Navigate to locations screen
  // Add new location
  // Verify it's selected
});
```

---

## Deployment Checklist

### Pre-Release
- [ ] Update version number
- [ ] Review all error handling
- [ ] Test on physical devices
- [ ] Verify API keys are correct
- [ ] Test offline functionality
- [ ] Check battery consumption
- [ ] Review permission requests
- [ ] Test all screens and flows
- [ ] Verify notification settings
- [ ] Check app icon and splash screen

### Release
- [ ] Create signed APK (Android)
- [ ] Create release build (iOS)
- [ ] Submit to Play Store / App Store
- [ ] Create release notes
- [ ] Monitor crash reports

### Post-Release
- [ ] Monitor user feedback
- [ ] Track analytics
- [ ] Fix critical bugs
- [ ] Plan next version features

---

## Future Enhancement Ideas

### Phase 2 (Weeks 5-8)
1. Advanced alert system with customization
2. Weather-triggered automations (IFTTT)
3. Radar and precipitation mapping
4. Social features (share weather)

### Phase 3 (Weeks 9-12)
1. Machine learning for weather patterns
2. Activity recommendations engine
3. Health impact analysis
4. Personalized insights

### Phase 4 (Weeks 13-16)
1. AI weather assistant (voice)
2. Crowdsourced weather reports
3. Smart home integration
4. Wearable device support

---

## Troubleshooting Guide

### Common Issues

1. **App crashes on startup**
   - Check Hive box initialization
   - Verify all dependencies are installed
   - Run `flutter clean && flutter pub get`

2. **Location always null**
   - Verify permissions are granted
   - Check device has location enabled
   - Test on physical device

3. **API key invalid**
   - Verify API key in app_constants.dart
   - Check API is enabled in service
   - Ensure rate limits not exceeded

4. **Notifications not showing**
   - Check notification permissions
   - Verify notification channels created (Android)
   - Test on physical device

5. **Performance issues**
   - Profile with Flutter DevTools
   - Check for rebuilds using dev tools
   - Implement image caching
   - Use ListView.builder for lists

---

## Resources

- **Flutter Docs**: https://flutter.dev/docs
- **Riverpod Guide**: https://riverpod.dev
- **OpenWeatherMap API**: https://openweathermap.org/api
- **Material Design 3**: https://m3.material.io
- **Dart Packages**: https://pub.dev

---

**Document Version**: 1.0
**Last Updated**: 2024
**Status**: Complete for MVP (Phase 1)
