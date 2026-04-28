// lib/core/constants/app_constants.dart

class AppConstants {
  // API Configuration
  static const String openWeatherMapApiKey = 'YOUR_OPENWEATHER_API_KEY';
  static const String openWeatherMapBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String weatherGovBaseUrl = 'https://api.weather.gov';
  
  // Default Values
  static const double defaultLatitude = 24.8607;
  static const double defaultLongitude = 67.0011;
  static const String defaultLocationName = 'Karachi';
  
  // Cache Duration
  static const Duration weatherCacheDuration = Duration(minutes: 30);
  static const Duration locationCacheDuration = Duration(hours: 1);
  
  // Network Timeouts
  static const Duration networkTimeout = Duration(seconds: 30);
  
  // UI Constants
  static const int maxSavedLocations = 10;
  static const int forecastDaysCount = 10;
  static const int hourlyForecastCount = 24;
  
  // Temperature Units
  static const String temperatureUnitCelsius = '°C';
  static const String temperatureUnitFahrenheit = '°F';
  
  // Notification Channels
  static const String criticalAlertsChannel = 'critical_alerts';
  static const String weatherUpdatesChannel = 'weather_updates';
  static const String informationalChannel = 'informational';
}

class UiConstants {
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXL = 24.0;
  
  static const double paddingXS = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXL = 32.0;
  
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXL = 48.0;
}
