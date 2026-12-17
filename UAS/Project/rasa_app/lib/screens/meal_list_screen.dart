import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/components.dart';

import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String? category;
  final String? area;

  const MealListScreen({
    super.key,
    this.category,
    this.area,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi api = MealApi();

  final TextEditingController searchController = TextEditingController();

  Timer? debounce;

  late Future<List<Meal>> result;

  List<Meal>? sourceMeals;
  Future<List<Meal>>? sourceRequest;

  String keyword = '';

  bool get hasFilter => widget.area != null || widget.category != null;

  String get title {
    if (widget.area != null) {
      return widget.area!;
    }

    if (widget.category != null) {
      return widget.category!;
    }

    return 'Cari resep';
  }

  @override
  void initState() {
    super.initState();
    result = fetch('');
  }

  Future<List<Meal>> fetch(String query) async {
    final search = query.trim().toLowerCase();

    // Pencarian umum melalui API.
    if (!hasFilter) {
      if (search.isEmpty) return [];

      return api.search(query.trim());
    }

    // Filter negara atau kategori.
    if (sourceMeals == null) {
      try {
        sourceRequest ??= widget.area != null
            ? api.byArea(widget.area!)
            : api.byCategory(widget.category!);

        sourceMeals = await sourceRequest!;
      } catch (error) {
        sourceRequest = null;
        rethrow;
      }
    }

    final meals = sourceMeals ?? [];

    if (search.isEmpty) {
      return meals;
    }

    return meals.where((meal) {
      return meal.name.toLowerCase().contains(search);
    }).toList();
  }

  void searchNow(String value) {
    debounce?.cancel();

    if (!mounted) return;

    setState(() {
      keyword = value.trim();
      result = fetch(keyword);
    });
  }

  void onSearchChanged(String value) {
    debounce?.cancel();

    debounce = Timer(
      const Duration(milliseconds: 500),
      () {
        if (mounted) {
          searchNow(value);
        }
      },
    );
  }

  void retry() {
    debounce?.cancel();

    sourceMeals = null;
    sourceRequest = null;

    if (widget.area != null) {
      api.clearAreaCache();
    }

    searchNow(searchController.text);
  }

  void openDetail(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MealDetailScreen(id: meal.id),
      ),
    );
  }

  Widget emptyView() {
    final scheme = Theme.of(context).colorScheme;

    String message;

    if (!hasFilter && keyword.isEmpty) {
      message = 'Ketik nama masakan untuk mulai mencari resep.';
    } else if (keyword.isNotEmpty) {
      message = 'Resep tidak ditemukan. Coba kata kunci lain.';
    } else if (widget.area != null) {
      message = 'Belum ada resep tersedia untuk wilayah '
          '${widget.area}.';
    } else {
      message = 'Belum ada resep tersedia pada kategori ini.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              !hasFilter && keyword.isEmpty
                  ? Icons.search
                  : Icons.no_food_outlined,
              size: 60,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1000,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  16,
                  18,
                  8,
                ),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: onSearchChanged,
                  onSubmitted: searchNow,
                  decoration: InputDecoration(
                    hintText: 'Cari nama resep',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (searchController.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              searchController.clear();
                              searchNow('');
                            },
                            icon: const Icon(Icons.close),
                          ),
                        IconButton(
                          tooltip: 'Cari resep',
                          onPressed: () {
                            searchNow(searchController.text);
                          },
                          icon: const Icon(Icons.arrow_forward),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                child: Text(
                  widget.area != null
                      ? 'Resep dari ${widget.area}. '
                          'Pencarian hanya pada wilayah ini.'
                      : widget.category != null
                          ? 'Resep kategori ${widget.category}.'
                          : 'Gunakan nama masakan dalam '
                              'bahasa Inggris untuk resep API.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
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
                      return emptyView();
                    }

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            '${meals.length} resep ditemukan',
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: RecipeGrid(
                            meals: meals,
                            onTap: openDetail,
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
