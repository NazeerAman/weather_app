// lib/presentation/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:weather_intelligence_app/forecast_widgets.dart';
import 'package:weather_intelligence_app/loading_widgets.dart';
import 'package:weather_intelligence_app/weather_model.dart';
import 'package:weather_intelligence_app/weather_providers.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late RefreshController _refreshController;

  @override
  void initState() {
    super.initState();
    _refreshController = RefreshController(initialRefresh: false);
    _initializeApp();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _initializeApp() async {
    // Initialize local data sources
    final localDatasource = ref.read(localWeatherDatasourceProvider);
    await localDatasource.initializeBoxes();
  }

  void _onRefresh() async {
    try {
      final selectedLocation = ref.read(selectedLocationProvider);
      if (selectedLocation != null) {
        await ref.refresh(
          refreshWeatherProvider(selectedLocation),
        );
      }
      _refreshController.refreshCompleted();
    } catch (e) {
      _refreshController.refreshFailed();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to refresh: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedLocation = ref.watch(selectedLocationProvider);
    final weatherAsync = ref.watch(weatherProvider(selectedLocation));
    final alertsAsync = ref.watch(weatherAlertsProvider(selectedLocation));

    if (selectedLocation == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Weather Intelligence'),
        ),
        body: const Center(
          child: Text('No location selected'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Intelligence'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.location_on),
            onPressed: () {
              Navigator.of(context).pushNamed('/locations');
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).pushNamed('/settings');
            },
          ),
        ],
      ),
      body: SmartRefresher(
        controller: _refreshController,
        onRefresh: _onRefresh,
        child: weatherAsync.when(
          data: (weather) {
            final WeatherModel weatherModel = weather as WeatherModel;
            return SingleChildScrollView(
              child: Column(
                children: [
                  // Current Weather Card
                  CurrentWeatherCard(weather: weatherModel),
                  
                  const SizedBox(height: 24),
                  
                  // Alerts Section
                  alertsAsync.when(
                    data: (alerts) {
                      if (alerts.isNotEmpty) {
                        return WeatherAlertsSection(alerts: alerts);
                      }
                      return const SizedBox.shrink();
                    },
                    loading: () => const LoadingShimmer(),
                    error: (error, stack) => const SizedBox.shrink(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Hourly Forecast
                  HourlyForecastSection(forecasts: weatherModel.hourly),
                  
                  const SizedBox(height: 24),
                  
                  // Daily Forecast
                  DailyForecastSection(forecasts: weatherModel.daily),
                  
                  const SizedBox(height: 24),
                  
                  // Weather Details
                  WeatherDetailsSection(weather: weatherModel),
                  
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
          loading: () => const Center(
            child: LoadingShimmer(),
          ),
          error: (error, stackTrace) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load weather',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _onRefresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

extension on Object? {
  List<HourlyForecast> get hourly => null;
}

class CurrentWeatherCard extends StatelessWidget {
  final WeatherModel weather;

  const CurrentWeatherCard({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: _getGradient(weather.current.weatherMain),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            weather.locationName,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weather.current.weatherDescription.capitalize(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weather.current.temperature.toStringAsFixed(0)}°C',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feels like ${weather.current.feelsLike.toStringAsFixed(0)}°C',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Humidity: ${weather.current.humidity}%',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  LinearGradient _getGradient(String weatherMain) {
    final main = weatherMain.toLowerCase();
    if (main.contains('rain')) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF5C6BC0), Color(0xFF42A5F5)],
      );
    } else if (main.contains('cloud')) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB0BEC5), Color(0xFF90A4AE)],
      );
    }
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFB74D), Color(0xFFFFA726)],
    );
  }
}

class WeatherAlertsSection extends StatelessWidget {
  final List<WeatherAlert> alerts;

  const WeatherAlertsSection({
    super.key,
    required this.alerts,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weather Alerts',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ...alerts.map((alert) {
            final color = _getAlertColor(alert.severity);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  border: Border.left(
                    side: BorderSide(color: color, width: 4),
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning, color: color, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            alert.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      alert.description,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _getAlertColor(String severity) {
    switch (severity) {
      case 'Critical':
        return Colors.red;
      case 'Important':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}

extension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }
}
