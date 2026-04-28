# Quick Start Guide

## 🚀 Get the App Running in 5 Minutes

### Step 1: Get Your API Key (2 minutes)
1. Visit https://openweathermap.org/api
2. Sign up for a free account
3. Get your API key from the dashboard
4. Copy the key

### Step 2: Configure the App (1 minute)
1. Open `lib/core/constants/app_constants.dart`
2. Find this line:
   ```dart
   static const String openWeatherMapApiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
   ```
3. Replace with your key:
   ```dart
   static const String openWeatherMapApiKey = 'abc123xyz456...'; // Your actual key
   ```
4. Save the file

### Step 3: Install Dependencies (2 minutes)
```bash
cd weather_app
flutter pub get
```

### Step 4: Run the App
```bash
flutter run
```

That's it! 🎉

---

## 📱 What You'll See

1. **Home Screen**
   - Current weather for San Francisco
   - Temperature, humidity, wind speed
   - 24-hour hourly forecast
   - 7-day daily forecast
   - Pull-to-refresh to update

2. **Location Tab**
   - Search for any city
   - Tap to change location
   - Weather updates automatically

3. **Settings Tab**
   - Change temperature unit (°C/°F)
   - Change wind speed unit (m/s, km/h, mph)
   - About information

---

## 🌍 Try Different Locations

In the app:
1. Tap the "Location" tab
2. Search: "London", "Tokyo", "Sydney", "New York", etc.
3. Tap a result to see weather for that location

---

## 🔧 Troubleshooting

### "Error: Failed to fetch weather"
- Check your API key is correct
- Make sure you're connected to the internet
- Wait 1-2 minutes for API to activate (new keys)

### "Error: Location permission denied"
- Go to Settings > Apps > Weather Intelligence > Permissions
- Enable "Location"
- Restart the app

### App is slow / not refreshing
- Try pulling down the home screen to refresh
- Check your internet connection
- Clear app cache: Settings > Apps > Weather Intelligence > Storage > Clear Cache

---

## 📚 Next Steps

After confirming it works:

1. **Read the documentation**
   - `IMPLEMENTATION_GUIDE.md` - Full architecture guide
   - `PROJECT_SUMMARY.md` - Complete feature list

2. **Explore the code**
   - Start in `lib/main.dart`
   - Check `lib/presentation/screens/home_screen.dart`
   - Look at `lib/data/repositories/weather_repository.dart`

3. **Add features**
   - See Phase 2 features in PROJECT_SUMMARY.md
   - Follow the existing patterns
   - Add tests as you go

4. **Deploy**
   - Build APK: `flutter build apk --release`
   - Build IPA: `flutter build ios --release`
   - Push to stores

---

## 🎯 Key Files to Know

```
lib/
├── main.dart                              ← Start here (App entry point)
├── presentation/
│   ├── screens/home_screen.dart          ← Weather display
│   └── providers/weather_providers.dart   ← State management
├── data/
│   ├── repositories/weather_repository.dart   ← Data layer
│   └── services/
│       ├── weather_api_service.dart       ← API calls
│       └── location_service.dart          ← GPS
└── core/
    ├── constants/app_constants.dart       ← Config (your API key)
    └── theme/app_theme.dart              ← Colors and styling
```

---

## 💡 Pro Tips

1. **Change Default Location**
   - Edit `AppConstants.defaultLatitude` and `defaultLongitude`
   - Default: San Francisco (37.7749, -122.4194)

2. **Change Update Frequency**
   - In `home_screen.dart`, adjust `Duration` in `RefreshIndicator`

3. **Add More Forecast Days**
   - Modify `daily.length > 7` to `daily.length > 10` in `home_screen.dart`

4. **Customize Colors**
   - Edit `lib/core/theme/app_theme.dart`
   - Check `AppColors` class

5. **Enable/Disable Features**
   - Use `FeatureFlags` in `app_constants.dart`

---

## 🐛 Debug Mode

Add to `main.dart` to enable verbose logging:
```dart
import 'package:logger/logger.dart';

// Already enabled - check console for logs when running
flutter run -v
```

---

## 📊 App Size

- **APK**: ~40-50 MB
- **IPA**: ~60-80 MB
- **Runtime Memory**: ~80-120 MB

---

## ✅ Verification Checklist

After running the app:
- [ ] App launches without errors
- [ ] Current weather displays (temperature, humidity, wind)
- [ ] Can scroll to see hourly and daily forecasts
- [ ] Pull-to-refresh works
- [ ] Can search for a new location
- [ ] Location updates when selected
- [ ] Temperature unit changes in settings
- [ ] App works in light and dark modes

---

## 🆘 Still Having Issues?

1. **Check the logs**
   ```bash
   flutter run -v
   ```

2. **Verify API key**
   - Is it correctly pasted in `app_constants.dart`?
   - From https://openweathermap.org/api?

3. **Check network**
   - Can you browse the web?
   - Try a different WiFi/mobile network

4. **Restart everything**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

5. **Check Flutter version**
   ```bash
   flutter --version
   # Should be 3.2.0 or higher
   ```

---

## 📞 Additional Resources

- **Flutter Docs**: https://flutter.dev/docs
- **OpenWeather API**: https://openweathermap.org/api
- **Riverpod Docs**: https://riverpod.dev
- **Material Design**: https://material.io

---

**You're all set! Enjoy the Weather Intelligence app! 🌤️**
