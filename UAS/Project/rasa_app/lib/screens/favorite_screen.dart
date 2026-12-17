import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/local_storage.dart';
import '../widgets/components.dart';

import 'meal_detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  late Future<List<Meal>> result;

  final TextEditingController searchController = TextEditingController();

  String keyword = '';
  bool removing = false;

  @override
  void initState() {
    super.initState();
    result = LocalStorage.getFavorites();
  }

  void reload() {
    if (!mounted) return;

    setState(() {
      result = LocalStorage.getFavorites();
    });
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> openDetail(Meal meal) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MealDetailScreen(id: meal.id),
      ),
    );

    if (mounted) {
      reload();
    }
  }

  Future<void> removeMeal(Meal meal) async {
    if (removing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus favorit?'),
          content: Text(
            'Hapus ${meal.name} dari koleksi favorit?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || removing) {
      return;
    }

    setState(() => removing = true);

    try {
      await LocalStorage.removeFavorite(meal.id);

      if (!mounted) return;

      reload();
      message('Resep dihapus dari favorit.');
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => removing = false);
      }
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget emptyView() {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: scheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              'Belum ada resep favorit',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Jelajahi resep dan tekan ikon hati '
              'untuk menyimpan masakan yang kamu sukai.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (Navigator.of(context).canPop()) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Kembali'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget mealCard(Meal meal) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openDetail(meal),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                height: 110,
                child: FoodImage(meal.image),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        meal.area.isEmpty ? 'Resep favorit' : meal.area,
                        style: TextStyle(
                          color: scheme.primary,
                        ),
                      ),
                      if (meal.id.startsWith('local_')) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Koleksi Rasa',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus favorit',
                onPressed: removing ? null : () => removeMeal(meal),
                icon: Icon(
                  Icons.favorite,
                  color: scheme.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resep favorit'),
        actions: [
          IconButton(
            tooltip: 'Perbarui favorit',
            onPressed: reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Meal>>(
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

          final allMeals = snapshot.data ?? [];

          if (allMeals.isEmpty) {
            return emptyView();
          }

          final meals = allMeals.where((meal) {
            final search = keyword.toLowerCase();

            return meal.name.toLowerCase().contains(search) ||
                meal.area.toLowerCase().contains(search) ||
                meal.category.toLowerCase().contains(search);
          }).toList();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 800,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      8,
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {
                          keyword = value.trim();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari resep favorit...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: keyword.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  searchController.clear();

                                  setState(() {
                                    keyword = '';
                                  });
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '${meals.length} dari '
                      '${allMeals.length} resep tersimpan',
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: meals.isEmpty
                        ? Center(
                            child: Text(
                              'Resep favorit tidak ditemukan.',
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              0,
                              20,
                              20,
                            ),
                            itemCount: meals.length,
                            itemBuilder: (context, index) {
                              return mealCard(meals[index]);
                            },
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
