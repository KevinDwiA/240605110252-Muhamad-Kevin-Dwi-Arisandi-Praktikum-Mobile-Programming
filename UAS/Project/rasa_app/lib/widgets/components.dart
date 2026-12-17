import 'package:flutter/material.dart';
import '../models/meal.dart';

const accent = Color(0xFFB74423);
const ink = Color(0xFF242C28);

class FoodImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const FoodImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
  });

  Widget placeholder(
    BuildContext context, {
    bool loading = false,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
            : Icon(
                Icons.restaurant,
                size: 40,
                color: scheme.primary,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return placeholder(context);
    }

    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stack) {
          return placeholder(context);
        },
      );
    }

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return placeholder(
          context,
          loading: true,
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return placeholder(context);
      },
    );
  }
}

class MealTile extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  const MealTile({
    super.key,
    required this.meal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.4,
              child: FoodImage(meal.image),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      meal.area.isNotEmpty ? meal.area : 'Lihat resep',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: scheme.primary,
                        fontSize: 12,
                      ),
                    ),
                    if (meal.id.startsWith('local_')) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Koleksi Rasa',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FailureView extends StatelessWidget {
  final Object error;
  final VoidCallback retry;

  const FailureView({
    super.key,
    required this.error,
    required this.retry,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: scheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: retry,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class RecipeGrid extends StatelessWidget {
  final List<Meal> meals;
  final void Function(Meal) onTap;

  const RecipeGrid({
    super.key,
    required this.meals,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, size) {
        final columns = size.maxWidth < 350
            ? 1
            : size.maxWidth < 650
                ? 2
                : 3;

        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

        final tileWidth = (size.maxWidth - 40 - (columns - 1) * 14) / columns;

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: tileWidth / 1.4 + 28 + 90 * textScale,
          ),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            final meal = meals[index];

            return MealTile(
              meal: meal,
              onTap: () => onTap(meal),
            );
          },
        );
      },
    );
  }
}
