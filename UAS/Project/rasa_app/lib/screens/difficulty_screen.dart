import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/meal_difficulty.dart';
import '../services/meal_api.dart';
import '../widgets/components.dart';

import 'meal_detail_screen.dart';

class DifficultyScreen extends StatefulWidget {
  final MealDifficulty difficulty;

  const DifficultyScreen({
    super.key,
    required this.difficulty,
  });

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  final MealApi api = MealApi();

  late Future<List<Meal>> result;

  @override
  void initState() {
    super.initState();
    result = fetch();
  }

  Future<List<Meal>> fetch() async {
    final responses = await Future.wait<List<Meal>>([
      api.search('chicken'),
      api.search('beef'),
      api.search('pasta'),
      api.search('fish'),
      api.search('soup'),
    ]);

    final uniqueMeals = <String, Meal>{};

    for (final meals in responses) {
      for (final meal in meals) {
        uniqueMeals[meal.id] = meal;
      }
    }

    final filtered = uniqueMeals.values.where((meal) {
      return calculateDifficulty(meal) == widget.difficulty;
    }).toList();

    filtered.sort(
      (a, b) => a.name.compareTo(b.name),
    );

    return filtered;
  }

  void retry() {
    setState(() {
      result = fetch();
    });
  }

  Color difficultyColor() {
    final dark = Theme.of(context).brightness == Brightness.dark;

    if (!dark) return widget.difficulty.color;

    switch (widget.difficulty) {
      case MealDifficulty.easy:
        return const Color(0xFF91D4A0);
      case MealDifficulty.medium:
        return const Color(0xFFF1CE75);
      case MealDifficulty.hard:
        return const Color(0xFFF4A09A);
    }
  }

  Color difficultyBackground() {
    final dark = Theme.of(context).brightness == Brightness.dark;

    if (!dark) {
      return widget.difficulty.backgroundColor;
    }

    switch (widget.difficulty) {
      case MealDifficulty.easy:
        return const Color(0xFF203D2C);
      case MealDifficulty.medium:
        return const Color(0xFF45391E);
      case MealDifficulty.hard:
        return const Color(0xFF482B2B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final difficulty = widget.difficulty;
    final color = difficultyColor();

    return Scaffold(
      appBar: AppBar(
        title: Text('Resep ${difficulty.label}'),
        actions: [
          IconButton(
            tooltip: 'Perbarui resep',
            onPressed: retry,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1000,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: difficultyBackground(),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        difficulty.icon,
                        size: 36,
                        color: color,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tingkat ${difficulty.label}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              difficulty.description,
                              style: TextStyle(
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Perkiraan berdasarkan bahan '
                              'dan instruksi memasak.',
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Meal>>(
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

                    final meals = snapshot.data ?? [];

                    if (meals.isEmpty) {
                      return Center(
                        child: Text(
                          'Belum ada resep yang sesuai.',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: [
                        Text(
                          '${meals.length} resep ditemukan',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            'Dari koleksi ayam, sapi, pasta, '
                            'ikan, dan sup.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(
                          child: RecipeGrid(
                            meals: meals,
                            onTap: (meal) {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (context) => MealDetailScreen(
                                    id: meal.id,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
