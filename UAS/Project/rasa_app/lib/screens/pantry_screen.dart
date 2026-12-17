import 'package:flutter/material.dart';

import '../services/pantry_service.dart';
import '../widgets/components.dart';
import 'meal_detail_screen.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  List<String> ingredients = [];
  List<PantryMatch> matches = [];

  bool loading = true;
  bool searching = false;
  bool editing = false;
  bool searched = false;

  Object? loadError;

  @override
  void initState() {
    super.initState();
    load();
  }

  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      loadError = null;
    });

    try {
      final data = await PantryService.getPantry();

      if (!mounted) return;

      setState(() {
        ingredients = data;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        loadError = error;
      });
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void resetResults() {
    matches = [];
    searched = false;
  }

  Future<void> addIngredient() async {
    if (editing || searching) return;

    setState(() => editing = true);

    try {
      final catalog = await PantryService.getIngredients();

      if (!mounted) return;

      final existing = ingredients.map(PantryService.normalize).toSet();

      final options = catalog.where((name) {
        return !existing.contains(
          PantryService.normalize(name),
        );
      }).toList();

      String query = '';

      final selected = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, updateDialog) {
              final filtered = options.where((name) {
                return name.toLowerCase().contains(query.toLowerCase());
              }).toList();

              return AlertDialog(
                title: const Text('Tambah bahan'),
                content: SizedBox(
                  width: 400,
                  height: 360,
                  child: Column(
                    children: [
                      TextField(
                        autofocus: true,
                        onChanged: (value) {
                          updateDialog(() {
                            query = value.trim();
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Cari bahan dalam bahasa Inggris',
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                                child: Text(
                                  'Bahan tidak ditemukan.',
                                ),
                              )
                            : ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final name = filtered[index];

                                  return ListTile(
                                    title: Text(name),
                                    trailing: const Icon(
                                      Icons.add_circle_outline,
                                    ),
                                    onTap: () {
                                      Navigator.pop(
                                        dialogContext,
                                        name,
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Tutup'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (selected == null || !mounted) return;

      await PantryService.addIngredient(selected);

      final data = await PantryService.getPantry();

      if (!mounted) return;

      setState(() {
        ingredients = data;
        resetResults();
      });

      message('$selected berhasil ditambahkan.');
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => editing = false);
      }
    }
  }

  Future<void> removeIngredient(String name) async {
    if (editing || searching) return;

    setState(() => editing = true);

    try {
      await PantryService.removeIngredient(name);

      final data = await PantryService.getPantry();

      if (!mounted) return;

      setState(() {
        ingredients = data;
        resetResults();
      });
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => editing = false);
      }
    }
  }

  Future<void> clearIngredients() async {
    if (editing || searching) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Kosongkan bahan?'),
          content: const Text(
            'Seluruh bahan makanan akan dihapus '
            'dari koleksi akunmu.',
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

    if (confirmed != true || !mounted || editing || searching) {
      return;
    }

    setState(() => editing = true);

    try {
      await PantryService.clearPantry();

      if (!mounted) return;

      setState(() {
        ingredients = [];
        resetResults();
      });
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => editing = false);
      }
    }
  }

  Future<void> findRecipes() async {
    if (ingredients.isEmpty || searching || editing) {
      return;
    }

    setState(() {
      searching = true;
      searched = false;
      matches = [];
    });

    try {
      final result = await PantryService.recommend(
        List<String>.from(ingredients),
      );

      if (!mounted) return;

      setState(() {
        matches = result;
        searched = true;
      });
    } catch (error) {
      message(error.toString());
    } finally {
      if (mounted) {
        setState(() => searching = false);
      }
    }
  }

  Color scoreColor(double score) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    if (score >= 0.75) {
      return dark ? const Color(0xFF91D4A0) : const Color(0xFF278143);
    }

    if (score >= 0.5) {
      return dark ? const Color(0xFFF1CE75) : const Color(0xFF946200);
    }

    return dark ? const Color(0xFFF4A09A) : const Color(0xFFC0392B);
  }

  Widget matchCard(PantryMatch match) {
    final scheme = Theme.of(context).colorScheme;
    final color = scoreColor(match.score);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => MealDetailScreen(id: match.meal.id),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2,
              child: FoodImage(match.meal.image),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    match.meal.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    match.meal.area,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Kecocokan bahan'),
                      ),
                      Text(
                        '${match.percentage}%',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: match.score,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(10),
                    color: color,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${match.available.length} dari '
                    '${match.total} bahan tersedia.',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Bahan tersedia',
                    style: TextStyle(
                      color: scoreColor(1),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(match.available.join(', ')),
                  const SizedBox(height: 10),
                  Text(
                    'Bahan yang masih kurang',
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    match.missing.isEmpty
                        ? 'Semua jenis bahan tersedia!'
                        : match.missing.join(', '),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Lihat resep',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_forward,
                        color: scheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bahan saya'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan bahan',
            onPressed: ingredients.isEmpty || editing || searching
                ? null
                : clearIngredients,
            icon: const Icon(
              Icons.delete_outline,
            ),
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : loadError != null
              ? FailureView(
                  error: loadError!,
                  retry: load,
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 760,
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF243C30),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.kitchen_outlined,
                                size: 42,
                                color: Color(0xFFF0C38E),
                              ),
                              SizedBox(height: 14),
                              Text(
                                'Apa yang ada di dapurmu?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Tambahkan bahan yang kamu '
                                'miliki dan temukan resep '
                                'yang paling sesuai.',
                                style: TextStyle(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Bahan tersedia '
                                '(${ingredients.length})',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Tambah bahan',
                              onPressed:
                                  editing || searching ? null : addIngredient,
                              icon: const Icon(
                                Icons.add_circle_outline,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (ingredients.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              'Belum ada bahan. '
                              'Tambahkan bahan makanan '
                              'yang tersedia di rumah.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ingredients.map((name) {
                              return InputChip(
                                label: Text(name),
                                onDeleted: editing || searching
                                    ? null
                                    : () => removeIngredient(
                                          name,
                                        ),
                              );
                            }).toList(),
                          ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed:
                              editing || searching ? null : addIngredient,
                          icon: const Icon(Icons.add),
                          label: Text(
                            editing ? 'Memproses...' : 'Tambah bahan',
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: ingredients.isEmpty || searching || editing
                              ? null
                              : findRecipes,
                          icon: searching
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.auto_awesome,
                                ),
                          label: Text(
                            searching
                                ? 'Mencocokkan bahan...'
                                : 'Cari resep yang cocok',
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (searching)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'Mengambil dan memeriksa '
                                'bahan resep dari API...',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        if (searched) ...[
                          const Text(
                            'Rekomendasi resep',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${matches.length} rekomendasi '
                            'dari kandidat yang diperiksa.',
                            style: TextStyle(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (matches.isEmpty)
                            const Text(
                              'Belum ditemukan resep '
                              'yang cocok. Coba tambahkan '
                              'bahan lainnya.',
                            ),
                          ...matches.map(matchCard),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }
}
