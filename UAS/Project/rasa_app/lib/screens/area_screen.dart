import 'package:flutter/material.dart';

import '../services/meal_api.dart';
import '../services/extra_recipes.dart';
import '../widgets/components.dart';

import 'meal_list_screen.dart';

class AreaScreen extends StatefulWidget {
  const AreaScreen({super.key});

  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  final MealApi api = MealApi();

  final TextEditingController searchController = TextEditingController();

  late Future<List<String>> areas;

  String keyword = '';

  @override
  void initState() {
    super.initState();
    areas = api.areas();
  }

  String countryName(String area) {
    return ExtraRecipes.countries[area] ?? area;
  }

  void reload() {
    api.clearAreaCache();

    setState(() {
      areas = api.areas();
    });
  }

  void openArea(String area) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MealListScreen(
          area: area,
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuliner dunia'),
        actions: [
          IconButton(
            tooltip: 'Perbarui wilayah',
            onPressed: reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<String>>(
        future: areas,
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

          final allAreas = snapshot.data ?? [];

          final filteredAreas = allAreas.where((area) {
            final country = countryName(area).toLowerCase();

            return country.contains(keyword) ||
                area.toLowerCase().contains(keyword);
          }).toList();

          filteredAreas.sort((first, second) {
            return countryName(first).compareTo(
              countryName(second),
            );
          });

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 800,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jelajahi kuliner dunia',
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Temukan berbagai resep khas '
                          'dari negara dan wilayah di dunia.',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${allAreas.length} wilayah terdaftar',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              keyword = value.trim().toLowerCase();
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Cari negara atau wilayah...',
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
                        const SizedBox(height: 12),
                        Text(
                          '${filteredAreas.length} wilayah ditampilkan',
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filteredAreas.isEmpty
                        ? Center(
                            child: Text(
                              'Wilayah tidak ditemukan.',
                              style: TextStyle(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            itemCount: filteredAreas.length,
                            itemBuilder: (context, index) {
                              final area = filteredAreas[index];

                              return Card(
                                margin: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: scheme.primaryContainer,
                                    child: Icon(
                                      Icons.public,
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                  title: Text(
                                    countryName(area),
                                    style: TextStyle(
                                      color: scheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    countryName(area) != area
                                        ? area
                                        : 'Lihat resep wilayah ini',
                                    style: TextStyle(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.chevron_right,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  onTap: () => openArea(area),
                                ),
                              );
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
