import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/theme_service.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool loading = true;
  bool busy = false;
  bool reminderEnabled = false;

  TimeOfDay reminderTime = const TimeOfDay(hour: 17, minute: 0);

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        reminderEnabled = prefs.getBool('rasa_reminder_enabled') ?? false;

        reminderTime = TimeOfDay(
          hour: prefs.getInt('rasa_reminder_hour') ?? 17,
          minute: prefs.getInt('rasa_reminder_minute') ?? 0,
        );

        loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => loading = false);
      message(error.toString());
    }
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> saveReminder(
    bool enabled,
    TimeOfDay time,
  ) async {
    if (busy) return;

    setState(() => busy = true);

    try {
      if (enabled) {
        await NotificationService.scheduleDaily(time);
      } else {
        await NotificationService.cancelDaily();
      }

      final prefs = await SharedPreferences.getInstance();

      await prefs.setBool(
        'rasa_reminder_enabled',
        enabled,
      );

      await prefs.setInt(
        'rasa_reminder_hour',
        time.hour,
      );

      await prefs.setInt(
        'rasa_reminder_minute',
        time.minute,
      );

      if (!mounted) return;

      setState(() {
        reminderEnabled = enabled;
        reminderTime = time;
      });

      message(
        enabled
            ? 'Pengingat memasak diaktifkan.'
            : 'Pengaturan pengingat disimpan.',
      );
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  Future<void> pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: reminderTime,
    );

    if (selected == null || !mounted) return;

    await saveReminder(
      reminderEnabled,
      selected,
    );
  }

  Future<void> testNotification() async {
    if (busy) return;

    setState(() => busy = true);

    try {
      await NotificationService.testNotification();

      message('Notifikasi percobaan dikirim.');
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Tampilan',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ValueListenableBuilder<ThemeMode>(
                    valueListenable: ThemeService.mode,
                    builder: (context, mode, child) {
                      final dark = mode == ThemeMode.dark;

                      return SwitchListTile(
                        secondary: Icon(
                          dark ? Icons.dark_mode : Icons.light_mode,
                          color: scheme.primary,
                        ),
                        title: const Text('Dark mode'),
                        subtitle: Text(
                          dark ? 'Tema gelap aktif' : 'Tema terang aktif',
                        ),
                        value: dark,
                        onChanged: (value) async {
                          try {
                            await ThemeService.setDarkMode(value);
                          } catch (error) {
                            message(error.toString());
                          }
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Pengingat memasak',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(
                      Icons.notifications_outlined,
                    ),
                    title: const Text(
                      'Notifikasi harian',
                    ),
                    subtitle: Text(
                      NotificationService.supported
                          ? 'Dapatkan inspirasi memasak setiap hari.'
                          : 'Fitur ini tersedia pada Android.',
                    ),
                    value: reminderEnabled && NotificationService.supported,
                    onChanged: busy || !NotificationService.supported
                        ? null
                        : (value) => saveReminder(
                              value,
                              reminderTime,
                            ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.schedule,
                    ),
                    title: const Text(
                      'Jam pengingat',
                    ),
                    subtitle: Text(
                      reminderTime.format(context),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                    ),
                    onTap: busy || !NotificationService.supported
                        ? null
                        : pickTime,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: busy || !NotificationService.supported
                      ? null
                      : testNotification,
                  icon: const Icon(
                    Icons.notifications_active_outlined,
                  ),
                  label: const Text(
                    'Coba notifikasi sekarang',
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Pengaturan tema dan notifikasi '
                  'disimpan pada perangkat ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
    );
  }
}
