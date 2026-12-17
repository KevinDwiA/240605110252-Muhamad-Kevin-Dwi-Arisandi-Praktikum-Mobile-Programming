import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/local_storage.dart';
import '../services/theme_service.dart';
import '../widgets/components.dart';

import 'favorite_screen.dart';
import 'settings_screen.dart';

class ProfileData {
  final String name;
  final String email;
  final int favoriteCount;

  const ProfileData({
    required this.name,
    required this.email,
    required this.favoriteCount,
  });
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<ProfileData> result;

  bool loggingOut = false;

  @override
  void initState() {
    super.initState();
    result = loadProfile();
  }

  Future<ProfileData> loadProfile() async {
    final name = await LocalStorage.getName();
    final favorites = await LocalStorage.getFavorites();

    return ProfileData(
      name: name,
      email: AuthService.currentUser?.email ?? '',
      favoriteCount: favorites.length,
    );
  }

  void reload() {
    if (!mounted) return;

    setState(() {
      result = loadProfile();
    });
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> editProfile(
    String currentName,
  ) async {
    String newName = currentName;

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit profil'),
          content: TextFormField(
            initialValue: currentName,
            autofocus: true,
            maxLength: 40,
            onChanged: (value) => newName = value,
            decoration: const InputDecoration(
              labelText: 'Nama pengguna',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (newName.trim().isNotEmpty) {
                  Navigator.pop(
                    dialogContext,
                    newName.trim(),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (name == null || !mounted) return;

    try {
      await LocalStorage.saveName(name);

      if (!mounted) return;

      reload();
      message('Profil berhasil diperbarui.');
    } catch (error) {
      message(error.toString());
    }
  }

  Future<void> openFavorites() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => const FavoriteScreen(),
      ),
    );

    if (mounted) reload();
  }

  void openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  Future<void> logout() async {
    if (loggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari akun?'),
          content: const Text(
            'Resep favorit dan bahan makanan '
            'tetap tersimpan dalam akunmu.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => loggingOut = true);

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.popUntil(
        context,
        (route) => route.isFirst,
      );
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => loggingOut = false);
      }
    }
  }

  void showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Rasa',
      applicationVersion: '2.0.0',
      applicationIcon: Icon(
        Icons.restaurant_menu,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
      children: const [
        Text(
          'Temukan rasa, ciptakan cerita.',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Rasa membantu pengguna menjelajahi '
          'resep dunia dan menemukan masakan '
          'berdasarkan bahan yang tersedia.',
        ),
        SizedBox(height: 12),
        Text(
          'Data resep utama: TheMealDB API.\n'
          'Data pelengkap: Koleksi Resep Rasa.\n'
          'Akun, favorit, dan bahan: Firebase.',
        ),
        SizedBox(height: 12),
        Text(
          'Muhamad Kevin Dwi Arisandi\n'
          '240605110252\n'
          'UAS Praktikum Mobile Programming',
        ),
      ],
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 24,
        bottom: 12,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: FutureBuilder<ProfileData>(
        future: result,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return FailureView(
              error: snapshot.error!,
              retry: reload,
            );
          }

          final data = snapshot.data!;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 700,
              ),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: const Color(0xFF243C30),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 45,
                          backgroundColor: const Color(0xFFF0C38E),
                          child: Text(
                            data.name.isEmpty
                                ? 'R'
                                : data.name[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF243C30),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          data.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data.email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 20),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFF0C38E),
                            side: const BorderSide(
                              color: Color(0xFFF0C38E),
                            ),
                          ),
                          onPressed: () {
                            editProfile(data.name);
                          },
                          icon: const Icon(
                            Icons.edit_outlined,
                          ),
                          label: const Text('Edit profil'),
                        ),
                      ],
                    ),
                  ),
                  sectionTitle('Koleksi saya'),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.favorite,
                        color: scheme.primary,
                      ),
                      title: const Text('Resep favorit'),
                      subtitle: Text(
                        '${data.favoriteCount} resep tersimpan',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: openFavorites,
                    ),
                  ),
                  sectionTitle('Tampilan'),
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
                  sectionTitle('Pengaturan akun'),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.notifications_outlined,
                        color: scheme.primary,
                      ),
                      title: const Text('Pengaturan'),
                      subtitle: const Text(
                        'Tema dan pengingat memasak',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: openSettings,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.info_outline,
                        color: scheme.primary,
                      ),
                      title: const Text('Tentang Rasa'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: showAbout,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.logout,
                        color: scheme.error,
                      ),
                      title: Text(
                        'Keluar dari akun',
                        style: TextStyle(
                          color: scheme.error,
                        ),
                      ),
                      onTap: loggingOut ? null : logout,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Rasa v2.0.0\n'
                    'UAS Mobile Programming',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
