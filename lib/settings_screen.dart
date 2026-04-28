// lib/presentation/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/weather_providers.dart';
import '../../data/models/weather_model.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late String temperatureUnit;
  late String windSpeedUnit;
  late bool enableNotifications;
  late bool enableBackgroundUpdates;
  late int refreshIntervalMinutes;
  late bool darkMode;
  late String language;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  void _loadPreferences() async {
    final prefs = await ref.read(userPreferencesProvider.future);
    if (prefs != null) {
      setState(() {
        temperatureUnit = prefs.temperatureUnit;
        windSpeedUnit = prefs.windSpeedUnit;
        enableNotifications = prefs.enableNotifications;
        enableBackgroundUpdates = prefs.enableBackgroundUpdates;
        refreshIntervalMinutes = prefs.refreshIntervalMinutes;
        darkMode = prefs.darkMode;
        language = prefs.language;
      });
    } else {
      // Set defaults
      setState(() {
        temperatureUnit = '°C';
        windSpeedUnit = 'm/s';
        enableNotifications = true;
        enableBackgroundUpdates = true;
        refreshIntervalMinutes = 30;
        darkMode = false;
        language = 'en';
      });
    }
  }

  void _savePreferences() async {
    final preferences = UserPreferences(
      temperatureUnit: temperatureUnit,
      windSpeedUnit: windSpeedUnit,
      enableNotifications: enableNotifications,
      enableBackgroundUpdates: enableBackgroundUpdates,
      refreshIntervalMinutes: refreshIntervalMinutes,
      darkMode: darkMode,
      language: language,
    );

    await ref.read(
      savePreferencesProvider(preferences),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferences saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Temperature Unit
            _SettingSection(
              title: 'Temperature Unit',
              children: [
                _RadioListTile(
                  title: 'Celsius (°C)',
                  value: '°C',
                  groupValue: temperatureUnit,
                  onChanged: (value) {
                    setState(() {
                      temperatureUnit = value!;
                    });
                  },
                ),
                _RadioListTile(
                  title: 'Fahrenheit (°F)',
                  value: '°F',
                  groupValue: temperatureUnit,
                  onChanged: (value) {
                    setState(() {
                      temperatureUnit = value!;
                    });
                  },
                ),
              ],
            ),

            // Wind Speed Unit
            _SettingSection(
              title: 'Wind Speed Unit',
              children: [
                _RadioListTile(
                  title: 'Meters per second (m/s)',
                  value: 'm/s',
                  groupValue: windSpeedUnit,
                  onChanged: (value) {
                    setState(() {
                      windSpeedUnit = value!;
                    });
                  },
                ),
                _RadioListTile(
                  title: 'Kilometers per hour (km/h)',
                  value: 'km/h',
                  groupValue: windSpeedUnit,
                  onChanged: (value) {
                    setState(() {
                      windSpeedUnit = value!;
                    });
                  },
                ),
                _RadioListTile(
                  title: 'Miles per hour (mph)',
                  value: 'mph',
                  groupValue: windSpeedUnit,
                  onChanged: (value) {
                    setState(() {
                      windSpeedUnit = value!;
                    });
                  },
                ),
              ],
            ),

            // Notifications
            _SettingSection(
              title: 'Notifications',
              children: [
                _SwitchListTile(
                  title: 'Enable Notifications',
                  value: enableNotifications,
                  onChanged: (value) {
                    setState(() {
                      enableNotifications = value;
                    });
                  },
                ),
                _SwitchListTile(
                  title: 'Background Updates',
                  value: enableBackgroundUpdates,
                  onChanged: (value) {
                    setState(() {
                      enableBackgroundUpdates = value;
                    });
                  },
                ),
              ],
            ),

            // Update Frequency
            _SettingSection(
              title: 'Update Frequency',
              children: [
                _RadioListTile(
                  title: 'Every 15 minutes',
                  value: 15,
                  groupValue: refreshIntervalMinutes,
                  onChanged: (value) {
                    setState(() {
                      refreshIntervalMinutes = value!;
                    });
                  },
                ),
                _RadioListTile(
                  title: 'Every 30 minutes',
                  value: 30,
                  groupValue: refreshIntervalMinutes,
                  onChanged: (value) {
                    setState(() {
                      refreshIntervalMinutes = value!;
                    });
                  },
                ),
                _RadioListTile(
                  title: 'Every hour',
                  value: 60,
                  groupValue: refreshIntervalMinutes,
                  onChanged: (value) {
                    setState(() {
                      refreshIntervalMinutes = value!;
                    });
                  },
                ),
              ],
            ),

            // Theme
            _SettingSection(
              title: 'Theme',
              children: [
                _SwitchListTile(
                  title: 'Dark Mode',
                  value: darkMode,
                  onChanged: (value) {
                    setState(() {
                      darkMode = value;
                    });
                  },
                ),
              ],
            ),

            // Language
            _SettingSection(
              title: 'Language',
              children: [
                _RadioListTile(
                  title: 'English',
                  value: 'en',
                  groupValue: language,
                  onChanged: (value) {
                    setState(() {
                      language = value!;
                    });
                  },
                ),
                _RadioListTile(
                  title: 'Urdu',
                  value: 'ur',
                  groupValue: language,
                  onChanged: (value) {
                    setState(() {
                      language = value!;
                    });
                  },
                ),
              ],
            ),

            // Save Button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _savePreferences,
                  child: const Text('Save Preferences'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }
}

class _RadioListTile<T> extends StatelessWidget {
  final String title;
  final T value;
  final T groupValue;
  final ValueChanged<T?> onChanged;

  const _RadioListTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: Radio<T>(
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
      ),
      onTap: () => onChanged(value),
    );
  }
}

class _SwitchListTile extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchListTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
      onTap: () => onChanged(!value),
    );
  }
}
