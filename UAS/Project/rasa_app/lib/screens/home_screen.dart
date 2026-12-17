import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/meal_difficulty.dart';
import '../services/meal_api.dart';
import '../widgets/components.dart';

import 'meal_list_screen.dart';
import 'meal_detail_screen.dart';
import 'area_screen.dart';
import 'difficulty_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi api = MealApi();

  late Future<List<MealCategory>> categoriesResult;
  late Future<List<Meal>> recommendationsResult;

  bool randomLoading = false;

  @override
  void initState() {
    super.initState();

    categoriesResult = api.categories();
    recommendationsResult = api.recommendedMeals(count: 6);
  }

  void reloadCategories() {
    setState(() {
      categoriesResult = api.categories();
    });
  }

  void reloadRecommendations() {
    setState(() {
      recommendationsResult = api.recommendedMeals(count: 6);
    });
  }

  Future<void> refreshHome() async {
    final categories = api.categories();
    final recommendations = api.recommendedMeals(count: 6);

    setState(() {
      categoriesResult = categories;
      recommendationsResult = recommendations;
    });

    await Future.wait<void>([
      categories.then<void>(
        (value) {},
        onError: (Object error, StackTrace stack) {},
      ),
      recommendations.then<void>(
        (value) {},
        onError: (Object error, StackTrace stack) {},
      ),
    ]);
  }

  void openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => const MealListScreen(),
      ),
    );
  }

  void openDetail(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MealDetailScreen(id: meal.id),
      ),
    );
  }

  Future<void> openRandom() async {
    if (randomLoading) return;

    setState(() => randomLoading = true);

    try {
      final meal = await api.randomMeal();

      if (!mounted) return;

      openDetail(meal);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => randomLoading = false);
      }
    }
  }

  Color difficultyColor(MealDifficulty difficulty) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    if (!dark) return difficulty.color;

    switch (difficulty) {
      case MealDifficulty.easy:
        return const Color(0xFF91D4A0);
      case MealDifficulty.medium:
        return const Color(0xFFF1CE75);
      case MealDifficulty.hard:
        return const Color(0xFFF4A09A);
    }
  }

  Color difficultyBackground(
    MealDifficulty difficulty,
  ) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    if (!dark) return difficulty.backgroundColor;

    switch (difficulty) {
      case MealDifficulty.easy:
        return const Color(0xFF203D2C);
      case MealDifficulty.medium:
        return const Color(0xFF45391E);
      case MealDifficulty.hard:
        return const Color(0xFF482B2B);
    }
  }

  Widget buildBanner() {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF293F34) : const Color(0xFF243C30),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DARI DAPUR DUNIA',
            style: TextStyle(
              color: Color(0xFFF0C38E),
              letterSpacing: 2,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Temukan rasa,\nciptakan cerita.',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 30,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Jelajahi resep untuk ide masak berikutnya.',
            style: TextStyle(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF0C38E),
              foregroundColor: const Color(0xFF243C30),
            ),
            onPressed: openSearch,
            icon: const Icon(Icons.explore_outlined),
            label: const Text('Mulai jelajah'),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget buildCategories(
    List<MealCategory> categories,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 128,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = categories[index];

          return SizedBox(
            width: 110,
            child: Material(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) => MealListScreen(
                        category: category.name,
                      ),
                    ),
                  );
                },
                child: Column(
                  children: [
                    SizedBox(
                      height: 82,
                      child: FoodImage(
                        category.image,
                        fit: BoxFit.contain,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            category.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget categorySection() {
    return FutureBuilder<List<MealCategory>>(
      future: categoriesResult,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 128,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Column(
            children: [
              const Text('Kategori gagal dimuat.'),
              TextButton(
                onPressed: reloadCategories,
                child: const Text('Coba lagi'),
              ),
            ],
          );
        }

        final categories = snapshot.data ?? [];

        if (categories.isEmpty) {
          return const Text(
            'Belum ada kategori makanan.',
          );
        }

        return buildCategories(categories);
      },
    );
  }

  Widget difficultyCard(
    MealDifficulty difficulty,
  ) {
    final color = difficultyColor(difficulty);

    return Expanded(
      child: Material(
        color: difficultyBackground(difficulty),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => DifficultyScreen(
                  difficulty: difficulty,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 20,
            ),
            child: Column(
              children: [
                Icon(
                  difficulty.icon,
                  color: color,
                  size: 32,
                ),
                const SizedBox(height: 10),
                Text(
                  difficulty.label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildMealCard(Meal meal) {
    final scheme = Theme.of(context).colorScheme;
    final difficulty = calculateDifficulty(meal);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: () => openDetail(meal),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                height: 120,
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
                        meal.area.isEmpty ? meal.category : meal.area,
                        style: TextStyle(
                          color: scheme.primary,
                        ),
                      ),
                      if (difficulty != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: difficultyBackground(
                              difficulty,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            difficulty.label,
                            style: TextStyle(
                              color: difficultyColor(
                                difficulty,
                              ),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget recommendationSection() {
    final scheme = Theme.of(context).colorScheme;

    return FutureBuilder<List<Meal>>(
      future: recommendationsResult,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: sectionTitle(
                    'Inspirasi hari ini',
                  ),
                ),
                IconButton(
                  tooltip: 'Perbarui rekomendasi',
                  onPressed: loading ? null : reloadRecommendations,
                  icon: Icon(
                    Icons.refresh,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            Text(
              'Temukan berbagai ide masakan dari seluruh dunia.',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (snapshot.hasError)
              Center(
                child: Column(
                  children: [
                    const Text(
                      'Rekomendasi gagal dimuat.',
                    ),
                    TextButton(
                      onPressed: reloadRecommendations,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              )
            else if ((snapshot.data ?? []).isEmpty)
              const Center(
                child: Text(
                  'Belum ada rekomendasi resep.',
                ),
              )
            else
              ...snapshot.data!.map(buildMealCard),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'rasa.',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w900,
            color: scheme.primary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Cari resep',
            onPressed: openSearch,
            icon: const Icon(Icons.search),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1000,
          ),
          child: RefreshIndicator(
            onRefresh: refreshHome,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                20,
                16,
                20,
                32,
              ),
              children: [
                buildBanner(),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.public,
                      color: scheme.primary,
                    ),
                    title: const Text(
                      'Jelajahi kuliner dunia',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Cari resep berdasarkan asal masakan',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const AreaScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: randomLoading ? null : openRandom,
                  icon: randomLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.shuffle),
                  label: Text(
                    randomLoading ? 'Mencari resep...' : 'Coba resep acak',
                  ),
                ),
                const SizedBox(height: 28),
                sectionTitle('Kategori makanan'),
                const SizedBox(height: 14),
                categorySection(),
                const SizedBox(height: 28),
                sectionTitle('Tingkat kesulitan'),
                const SizedBox(height: 6),
                Text(
                  'Pilih resep sesuai kemampuan memasakmu.',
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    difficultyCard(MealDifficulty.easy),
                    const SizedBox(width: 10),
                    difficultyCard(MealDifficulty.medium),
                    const SizedBox(width: 10),
                    difficultyCard(MealDifficulty.hard),
                  ],
                ),
                const SizedBox(height: 28),
                recommendationSection(),
                const SizedBox(height: 12),
                Text(
                  'Data dan foto dari TheMealDB API',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
