# Weather Intelligence App

A production-grade Flutter weather application featuring hyperlocal forecasts, intelligent alerting, activity-based recommendations, and advanced weather intelligence.

## Features

### Core Features (MVP - Phase 1)
- ✅ Real-time weather data integration (OpenWeatherMap, Weather.gov)
- ✅ Current conditions display with detailed metrics
- ✅ Hourly forecast (24 hours)
- ✅ Daily forecast (10 days)
- ✅ Location management (save multiple locations)
- ✅ Local caching for offline access
- ✅ Location-based automatic switching
- ✅ Pull-to-refresh functionality

### Phase 2: Enhanced Features
- 🔧 Severe weather alerts (Critical/Important/Informational)
- 🔧 Smart notification system
- 🔧 Multiple location support
- 🔧 Background weather updates
- 🔧 Offline mode with cached data

### Phase 3: Advanced Intelligence
- 🔧 Activity-based recommendations
- 🔧 Health & wellness tracking
- 🔧 Weather comparative analysis
- 🔧 Smart suggestions based on patterns

### Phase 4: Premium Features
- 🔧 Radar/precipitation mapping
- 🔧 AI weather assistant
- 🔧 Automation triggers (IFTTT)
- 🔧 Crowdsourced weather data

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart        # App-wide constants
│   └── theme/
│       └── app_theme.dart            # Material Design 3 theme
├── data/
│   ├── datasources/
│   │   ├── weather_api_client.dart   # Weather API integration
│   │   └── local_weather_datasource.dart  # Hive caching
│   ├── models/
│   │   └── weather_model.dart        # Data models (Freezed)
│   └── repositories/
│       └── weather_repository.dart   # Data abstraction layer
├── domain/
│   ├── entities/                     # Business logic entities
│   └── usecases/                     # Use cases
├── presentation/
│   ├── screens/
│   │   ├── home_screen.dart         # Main weather display
│   │   ├── settings_screen.dart     # User preferences
│   │   └── locations_screen.dart    # Location management
│   ├── widgets/
│   │   ├── weather_widgets.dart     # Weather display widgets
│   │   ├── forecast_widgets.dart    # Forecast widgets
│   │   └── loading_widgets.dart     # Loading states
│   └── providers/
│       └── weather_providers.dart   # Riverpod providers
├── services/
│   ├── location_service.dart        # Location management
│   └── notification_service.dart    # Notifications
└── main.dart                         # App entry point
```

## Dependencies

### Core Dependencies
- **State Management**: Flutter Riverpod 2.4.9
- **HTTP Client**: Dio 5.4.0
- **Location**: Geolocator 11.0.0, Geocoding 2.1.1
- **Local Storage**: Hive 2.2.3
- **Notifications**: Flutter Local Notifications 16.3.0
- **Charts**: FL Chart 0.66.0
- **Logging**: Logger 2.0.2

### UI Components
- Material Design 3
- Pull-to-refresh
- Shimmer loading effects
- Custom card layouts
- Responsive design

## Setup Instructions

### Prerequisites
- Flutter SDK >= 3.16.0
- Dart SDK >= 3.2.0
- Android Studio / Xcode
- OpenWeatherMap API Key

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/weather_intelligence_app.git
cd weather_intelligence_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure API Keys**

Create `.env` file in root directory:
```env
OPENWEATHER_MAP_API_KEY=your_api_key_here
GOOGLE_MAPS_API_KEY=your_google_maps_api_key
```

Update in `lib/core/constants/app_constants.dart`:
```dart
static const String openWeatherMapApiKey = 'YOUR_OPENWEATHER_API_KEY';
```

4. **Generate code**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

5. **Run the app**
```bash
flutter run
```

## Platform-Specific Setup

### Android Setup

1. Update `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34
    ndkVersion "25.2.9519653"
    
    defaultConfig {
        applicationId "com.weather.intelligence"
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

2. Update `AndroidManifest.xml` with API keys:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY" />
```

3. Ensure permissions are properly set (already included in provided AndroidManifest.xml)

### iOS Setup

1. Update `ios/Podfile`:
```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_LOCATION=1',
      ]
    end
  end
end
```

2. Update `ios/Runner/Info.plist` with Google Maps API key:
```xml
<key>com.google.ios.maps.API_KEY</key>
<string>YOUR_GOOGLE_MAPS_API_KEY</string>
```

3. Ensure Xcode build settings:
```
iOS Deployment Target: 12.0 or higher
```

## API Integration

### OpenWeatherMap
- **Endpoint**: `https://api.openweathermap.org/data/2.5`
- **Free Tier**: 5-day forecast, 60 calls/minute
- **Sign up**: https://openweathermap.org/api

### Weather.gov (NOAA)
- **Endpoint**: `https://api.weather.gov`
- **Cost**: Free
- **Coverage**: US only

## Code Generation

This project uses code generation for:
- Freezed data models (immutable classes)
- JSON serialization
- Riverpod providers

Run code generation:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Watch for changes:
```bash
flutter pub run build_runner watch
```

## Testing

### Unit Tests
```bash
flutter test
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

### Integration Tests
```bash
flutter test integration_test/
```

## Performance Optimization

1. **Image Caching**: Cached network images for weather icons
2. **Lazy Loading**: Forecast data loaded on demand
3. **Debouncing**: API calls debounced to prevent excessive requests
4. **Efficient List Rendering**: ListView.builder for large lists
5. **State Management**: Riverpod caching and providers

## Error Handling

The app implements robust error handling:
- Network error fallback to cached data
- User-friendly error messages
- Retry mechanisms for failed requests
- Comprehensive logging for debugging

## Offline Support

- Cached weather data for last 30 minutes
- Saved locations accessible without network
- User preferences stored locally
- Alert data cached for reference

## Security Considerations

1. **API Keys**: Store in environment variables (not in code)
2. **HTTPS Only**: All API requests use HTTPS
3. **Data Encryption**: Sensitive data encrypted in local storage
4. **Permission Handling**: Explicit user permission requests
5. **GDPR Compliance**: User data stored locally, not on servers

## Building for Release

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
cd ios
xcodebuild -workspace Runner.xcworkspace -scheme Runner -configuration Release -derivedDataPath build
```

## Troubleshooting

### Common Issues

1. **Location Permission Denied**
   - Check device permissions settings
   - Request permission again via app settings

2. **API Rate Limit Exceeded**
   - Implement request caching
   - Reduce refresh frequency
   - Upgrade API plan

3. **Map Not Loading**
   - Verify Google Maps API key
   - Check AndroidManifest.xml and Info.plist
   - Ensure API is enabled in Google Cloud Console

4. **Notifications Not Working**
   - Check notification permissions
   - Verify notification channels (Android)
   - Test on physical device (not emulator)

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Submit pull request

## License

This project is licensed under the MIT License - see LICENSE file for details.

## Support

For issues, questions, or suggestions:
- Create an issue on GitHub
- Contact: support@weatherintelligence.com
- Documentation: https://docs.weatherintelligence.com

## Changelog

### Version 1.0.0 (Current)
- Initial release with core features
- Weather API integration
- Location management
- Local caching
- Basic notifications

---

**Last Updated**: 2024
**Flutter Version**: 3.16+
**Dart Version**: 3.2+
