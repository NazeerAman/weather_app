// lib/presentation/widgets/weather_widgets.dart

import 'package:flutter/material.dart';
import '../../data/models/weather_model.dart';

class WeatherDetailsSection extends StatelessWidget {
  final WeatherModel weather;

  const WeatherDetailsSection({
    Key? key,
    required this.weather,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weather Details',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _DetailCard(
                icon: Icons.water_drop,
                label: 'Humidity',
                value: '${weather.current.humidity}%',
                context: context,
              ),
              _DetailCard(
                icon: Icons.speed,
                label: 'Wind Speed',
                value: '${weather.current.windSpeed.toStringAsFixed(1)} m/s',
                context: context,
              ),
              _DetailCard(
                icon: Icons.compress,
                label: 'Pressure',
                value: '${weather.current.pressure.toStringAsFixed(0)} mb',
                context: context,
              ),
              _DetailCard(
                icon: Icons.visibility,
                label: 'Visibility',
                value: '${(weather.current.visibility / 1000).toStringAsFixed(1)} km',
                context: context,
              ),
              _DetailCard(
                icon: Icons.wb_sunny,
                label: 'UV Index',
                value: '${weather.current.uvIndex.toStringAsFixed(1)}',
                context: context,
              ),
              _DetailCard(
                icon: Icons.thermostat,
                label: 'Feels Like',
                value: '${weather.current.feelsLike.toStringAsFixed(0)}°C',
                context: context,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final BuildContext context;

  const _DetailCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 32,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class SunriseSunsetCard extends StatelessWidget {
  final DateTime sunrise;
  final DateTime sunset;

  const SunriseSunsetCard({
    Key? key,
    required this.sunrise,
    required this.sunset,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sunriseTime = '${sunrise.hour.toString().padLeft(2, '0')}:${sunrise.minute.toString().padLeft(2, '0')}';
    final sunsetTime = '${sunset.hour.toString().padLeft(2, '0')}:${sunset.minute.toString().padLeft(2, '0')}';
    final daylight = sunset.difference(sunrise);
    final hours = daylight.inHours;
    final minutes = daylight.inMinutes % 60;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.orange.withOpacity(0.1),
            Colors.yellow.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sunrise & Sunset',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Icon(
                    Icons.wb_sunny,
                    size: 32,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sunrise',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  Text(
                    sunriseTime,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Icon(
                    Icons.wb_twilight,
                    size: 32,
                    color: Colors.deepOrange,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sunset',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  Text(
                    sunsetTime,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 32,
                    color: Colors.amber,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Daylight',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  Text(
                    '${hours}h ${minutes}m',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AirQualityCard extends StatelessWidget {
  final double aqi;
  final String status;

  const AirQualityCard({
    Key? key,
    required this.aqi,
    required this.status,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = _getAqiColor(aqi);

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.3),
              border: Border.all(color: color, width: 2),
            ),
            child: Center(
              child: Text(
                '${aqi.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Air Quality',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                Text(
                  status,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getAqiColor(double aqi) {
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.yellow;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;
    return Colors.maroon;
  }
}

extension on MaterialColor {
  // ignore: prefer_const_constructors
  static const maroon = Color(0xFF800000);
}
