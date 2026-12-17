import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/meal_difficulty.dart';
import '../services/meal_api.dart';
import '../services/local_storage.dart';
import '../widgets/components.dart';

class MealDetailScreen extends StatefulWidget {
  final String id;

  const MealDetailScreen({
    super.key,
    required this.id,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<Meal> result;

  bool isFavorite = false;
  bool favoriteReady = false;
  bool savingFavorite = false;

  final Set<int> checkedIngredients = {};

  @override
  void initState() {
    super.initState();

    result = MealApi().detail(widget.id);
    checkFavorite();
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> checkFavorite() async {
    try {
      final status = await LocalStorage.isFavorite(widget.id);

      if (!mounted) return;

      setState(() {
        isFavorite = status;
        favoriteReady = true;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => favoriteReady = false);

      message(
        'Data favorit tidak dapat dibaca.',
      );
    }
  }

  void retry() {
    setState(() {
      result = MealApi().detail(widget.id);
      checkedIngredients.clear();
    });

    checkFavorite();
  }

  Future<void> toggleFavorite(Meal meal) async {
    if (savingFavorite || !favoriteReady) return;

    setState(() => savingFavorite = true);

    try {
      final status = await LocalStorage.toggleFavorite(meal);

      if (!mounted) return;

      setState(() => isFavorite = status);

      message(
        status
            ? '${meal.name} disimpan ke favorit.'
            : '${meal.name} dihapus dari favorit.',
      );
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => savingFavorite = false);
      }
    }
  }

  Widget buildIngredientChecklist(Meal meal) {
    final scheme = Theme.of(context).colorScheme;
    final total = meal.ingredients.length;

    final checked = checkedIngredients.where((index) => index < total).length;

    final progress = total == 0 ? 0.0 : checked / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Bahan-bahan ($total)',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: checked == 0
                  ? null
                  : () {
                      setState(() {
                        checkedIngredients.clear();
                      });
                    },
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (total > 0) ...[
          Text(
            '$checked dari $total bahan disiapkan',
            style: TextStyle(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          if (checked == total)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),
              child: Text(
                'Semua bahan sudah siap!',
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 6),
          ...List.generate(total, (index) {
            final ingredient = meal.ingredients[index];

            final selected = checkedIngredients.contains(index);

            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                ingredient,
                style: TextStyle(
                  decoration: selected
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  color: selected ? scheme.onSurfaceVariant : scheme.onSurface,
                ),
              ),
              value: selected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    checkedIngredients.add(index);
                  } else {
                    checkedIngredients.remove(index);
                  }
                });
              },
            );
          }),
        ] else
          const Text('Bahan belum tersedia.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail resep'),
      ),
      body: FutureBuilder<Meal>(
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
              retry: retry,
            );
          }

          final meal = snapshot.data!;

          final difficulty = calculateDifficulty(meal);

          final isLocalRecipe = meal.id.startsWith('local_');

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 800,
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  32,
                ),
                children: [
                  if (isLocalRecipe) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Resep Koleksi Rasa',
                              style: TextStyle(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: AspectRatio(
                          aspectRatio: 1.5,
                          child: FoodImage(meal.image),
                        ),
                      ),
                      Positioned(
                        top: 14,
                        right: 14,
                        child: Material(
                          color: scheme.surface,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: IconButton(
                            tooltip: isFavorite
                                ? 'Hapus favorit'
                                : 'Tambahkan favorit',
                            onPressed: savingFavorite || !favoriteReady
                                ? null
                                : () => toggleFavorite(meal),
                            icon: savingFavorite
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: isFavorite
                                        ? scheme.error
                                        : scheme.primary,
                                    size: 28,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    meal.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (meal.category.isNotEmpty)
                        Chip(
                          avatar: const Icon(
                            Icons.restaurant_menu,
                            size: 16,
                          ),
                          label: Text(meal.category),
                        ),
                      if (meal.area.isNotEmpty)
                        Chip(
                          avatar: const Icon(
                            Icons.public,
                            size: 16,
                          ),
                          label: Text(meal.area),
                        ),
                      if (difficulty != null)
                        Chip(
                          backgroundColor: difficulty.backgroundColor,
                          avatar: Icon(
                            difficulty.icon,
                            color: difficulty.color,
                            size: 16,
                          ),
                          label: Text(
                            difficulty.label,
                            style: TextStyle(
                              color: difficulty.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (difficulty != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Tingkat kesulitan merupakan '
                      'perkiraan berdasarkan jumlah '
                      'bahan dan panjang instruksi.',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: savingFavorite || !favoriteReady
                        ? null
                        : () => toggleFavorite(meal),
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? scheme.error : scheme.primary,
                    ),
                    label: Text(
                      isFavorite ? 'Tersimpan di favorit' : 'Simpan ke favorit',
                    ),
                  ),
                  if (!favoriteReady)
                    TextButton(
                      onPressed: checkFavorite,
                      child: const Text(
                        'Muat ulang status favorit',
                      ),
                    ),
                  const SizedBox(height: 16),
                  buildIngredientChecklist(meal),
                  const Divider(height: 32),
                  const Text(
                    'Cara memasak',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    meal.instructions.trim().isEmpty
                        ? 'Instruksi belum tersedia.'
                        : meal.instructions,
                    style: const TextStyle(
                      height: 1.7,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isLocalRecipe
                        ? 'Sumber: Koleksi Resep Rasa. '
                            'Resep pelengkap versi sederhana.'
                        : 'Resep dan foto: TheMealDB. '
                            'Isi resep mengikuti bahasa sumber.',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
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
