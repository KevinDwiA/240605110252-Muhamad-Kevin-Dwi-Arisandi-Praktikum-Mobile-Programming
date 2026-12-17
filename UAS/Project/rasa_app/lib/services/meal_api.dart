import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';
import 'extra_recipes.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class MealApi {
  static const String _host = 'www.themealdb.com';
  static const String _basePath = '/api/json/v1/1';

  // Cache hasil pencarian berdasarkan negara.
  static final Map<String, List<Meal>> _areaCache = {};

  // Menyimpan nama negara dan nama wilayah dari API.
  static final Map<String, Set<String>> _areaAliases = {};

  static bool _areasLoaded = false;

  // Permintaan HTTP ke TheMealDB.
  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String> params = const {},
  ]) async {
    final uri = Uri.https(
      _host,
      '$_basePath/$endpoint',
      params.isEmpty ? null : params,
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw ApiException(
          'Server mengembalikan HTTP '
          '${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          'Format data server tidak sesuai.',
        );
      }

      return decoded;
    } on TimeoutException {
      throw const ApiException(
        'Waktu koneksi habis. Silakan coba lagi.',
      );
    } on ApiException {
      rethrow;
    } catch (error) {
      throw const ApiException(
        'Gagal mengambil data dari TheMealDB. '
        'Periksa koneksi internet.',
      );
    }
  }

  // Mengubah JSON menjadi List Meal.
  List<Meal> _meals(Map<String, dynamic> json) {
    final rows = json['meals'];

    if (rows == null) return [];

    if (rows is! List) {
      throw const ApiException(
        'Format daftar resep tidak sesuai.',
      );
    }

    return rows.whereType<Map>().map((item) {
      final data = Map<String, dynamic>.from(item);

      // Beberapa respons API menggunakan strCountry.
      if ((data['strArea'] ?? '').toString().trim().isEmpty) {
        data['strArea'] = data['strCountry'] ?? '';
      }

      return Meal.fromJson(data);
    }).where((meal) {
      return meal.id.trim().isNotEmpty;
    }).toList();
  }

  // Menghilangkan duplikasi berdasarkan ID resep.
  List<Meal> _unique(Iterable<Meal> meals) {
    final result = <String, Meal>{};

    for (final meal in meals) {
      result[meal.id] = meal;
    }

    return result.values.toList();
  }

  // Menggabungkan resep API dan lokal.
  List<Meal> _merge(
    List<Meal> online,
    List<Meal> local,
  ) {
    final onlineNames = online.map((meal) {
      return meal.name.trim().toLowerCase();
    }).toSet();

    return _unique([
      ...online,
      ...local.where((meal) {
        return !onlineNames.contains(
          meal.name.trim().toLowerCase(),
        );
      }),
    ]);
  }

  // Normalisasi nama.
  String _normalize(String value) {
    return value.trim().toLowerCase();
  }

  // Mencatat nama negara dan wilayah yang setara.
  void _registerAliases(
    String area,
    String country,
  ) {
    final aliases = <String>{
      if (area.trim().isNotEmpty) area.trim(),
      if (country.trim().isNotEmpty) country.trim(),
      ...ExtraRecipes.aliases(area),
      ...ExtraRecipes.aliases(country),
    };

    aliases.removeWhere((item) {
      return item.trim().isEmpty;
    });

    for (final alias in aliases) {
      final key = _normalize(alias);

      _areaAliases.putIfAbsent(key, () => <String>{}).addAll(aliases);
    }
  }

  // Mendapatkan semua alternatif nama suatu negara.
  Set<String> _aliasesFor(String area) {
    final result = <String>{
      area.trim(),
      ...ExtraRecipes.aliases(area),
      ...?_areaAliases[_normalize(area)],
    };

    for (final alias in result.toList()) {
      result.addAll(
        ExtraRecipes.aliases(alias),
      );

      final additional = _areaAliases[_normalize(alias)];

      if (additional != null) {
        result.addAll(additional);
      }
    }

    result.removeWhere((value) {
      return value.trim().isEmpty;
    });

    return result;
  }

  // Mencari resep asli dari API.
  Future<List<Meal>> _searchApi(String query) async {
    final keyword = query.trim();

    if (keyword.isEmpty) return [];

    final json = await _get(
      'search.php',
      {'s': keyword},
    );

    return _meals(json);
  }

  // Pencarian umum.
  // Mendukung resep API dan resep lokal.
  Future<List<Meal>> search(String query) async {
    final keyword = query.trim();

    if (keyword.isEmpty) return [];

    final local = ExtraRecipes.search(keyword);

    try {
      final online = await _searchApi(keyword);

      return _merge(online, local);
    } catch (error) {
      if (local.isNotEmpty) {
        return local;
      }

      rethrow;
    }
  }

  // Daftar kategori makanan.
  Future<List<MealCategory>> categories() async {
    final json = await _get('categories.php');

    final rows = json['categories'] as List<dynamic>? ?? [];

    return rows.whereType<Map>().map((item) {
      return MealCategory.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  // Filter berdasarkan kategori makanan.
  Future<List<Meal>> byCategory(
    String category,
  ) async {
    final name = category.trim();

    if (name.isEmpty) return [];

    final local = ExtraRecipes.byCategory(name);

    try {
      final json = await _get(
        'filter.php',
        {'c': name},
      );

      final online = _meals(json);

      return _merge(online, local);
    } catch (error) {
      if (local.isNotEmpty) {
        return local;
      }

      rethrow;
    }
  }

  // Mengambil daftar negara dari API.
  Future<List<String>> areas() async {
    final json = await _get(
      'list.php',
      {'a': 'list'},
    );

    final rows = json['meals'] as List<dynamic>? ?? [];

    final result = <String>{};

    _areaAliases.clear();

    for (final item in rows) {
      if (item is! Map) continue;

      final area = (item['strArea'] ?? '').toString().trim();

      final country = (item['strCountry'] ?? '').toString().trim();

      if (area.isEmpty && country.isEmpty) {
        continue;
      }

      _registerAliases(area, country);

      // Utamakan nama negara.
      if (country.isNotEmpty) {
        result.add(country);
      } else {
        result.add(
          ExtraRecipes.countries[area] ?? area,
        );
      }
    }

    // Memasukkan negara yang mempunyai resep lokal
    // apabila belum tersedia di daftar API.
    for (final meal in ExtraRecipes.recipes) {
      final aliases = _aliasesFor(meal.area).map(_normalize).toSet();

      final exists = result.any((area) {
        return aliases.contains(
          _normalize(area),
        );
      });

      if (!exists) {
        final country = ExtraRecipes.countries[meal.area] ?? meal.area;

        _registerAliases(meal.area, country);

        result.add(country);
      }
    }

    _areasLoaded = true;

    final sorted = result.toList();

    sorted.sort((first, second) {
      return first.toLowerCase().compareTo(
            second.toLowerCase(),
          );
    });

    return sorted;
  }

  // Menambahkan asal makanan pada respons filter
  // yang hanya memiliki ID, nama dan gambar.
  Meal _withArea(Meal meal, String area) {
    return Meal(
      id: meal.id,
      name: meal.name,
      image: meal.image,
      category: meal.category,
      area: meal.area.isEmpty ? area : meal.area,
      instructions: meal.instructions,
      ingredients: meal.ingredients,
    );
  }

  // Filter resep berdasarkan negara.
  Future<List<Meal>> byArea(
    String area,
  ) async {
    final name = area.trim();

    if (name.isEmpty) return [];

    final cacheKey = _normalize(name);

    final cached = _areaCache[cacheKey];

    if (cached != null) {
      return List<Meal>.from(cached);
    }

    // Pastikan daftar alias negara telah tersedia.
    if (!_areasLoaded) {
      try {
        await areas();
      } catch (error) {
        // Tetap gunakan alias lokal apabila
        // daftar negara gagal dimuat.
      }
    }

    final aliases = _aliasesFor(name);

    Object? lastError;

    bool receivedResponse = false;

    // TAHAP 1:
    // Cari menggunakan nama negara dan nama wilayah.
    for (final alias in aliases) {
      try {
        final json = await _get(
          'filter.php',
          {'a': alias},
        );

        receivedResponse = true;

        final online = _meals(json);

        if (online.isNotEmpty) {
          final result = _unique(
            online.map((meal) {
              return _withArea(meal, name);
            }),
          );

          _areaCache[cacheKey] = result;

          return List<Meal>.from(result);
        }
      } catch (error) {
        lastError = error;
      }
    }

    // TAHAP 2:
    // Cari menggunakan nama makanan khas negara.
    final keywords = <String>{
      for (final alias in aliases) ...ExtraRecipes.searchKeywords(alias),
    };

    final validAreas = aliases.map(_normalize).toSet();

    final alternativeResults = <Meal>[];

    for (final keyword in keywords) {
      try {
        final found = await _searchApi(keyword);

        receivedResponse = true;

        for (final meal in found) {
          final recipeAliases = _aliasesFor(meal.area).map(_normalize);

          final matches = recipeAliases.any(
            validAreas.contains,
          );

          if (matches) {
            alternativeResults.add(meal);
          }
        }
      } catch (error) {
        lastError = error;
      }
    }

    if (alternativeResults.isNotEmpty) {
      final result = _unique(
        alternativeResults,
      );

      _areaCache[cacheKey] = result;

      return List<Meal>.from(result);
    }

    // TAHAP 3:
    // Gunakan resep pelengkap lokal.
    final local = _unique([
      for (final alias in aliases) ...ExtraRecipes.byArea(alias),
    ]);

    if (local.isNotEmpty) {
      _areaCache[cacheKey] = local;

      return List<Meal>.from(local);
    }

    // Jangan menyatakan data kosong apabila
    // permintaan API sebenarnya gagal.
    if (!receivedResponse && lastError != null) {
      throw lastError;
    }

    if (lastError != null) {
      throw const ApiException(
        'Sebagian pencarian resep gagal. '
        'Silakan coba lagi.',
      );
    }

    return [];
  }

  // Menghapus cache negara.
  void clearAreaCache() {
    _areaCache.clear();
    _areaAliases.clear();
    _areasLoaded = false;
  }

  // Mengambil resep acak.
  Future<Meal> randomMeal() async {
    final json = await _get('random.php');

    final meals = _meals(json);

    if (meals.isEmpty) {
      throw const ApiException(
        'Resep acak belum tersedia.',
      );
    }

    return meals.first;
  }

  // Rekomendasi resep dinamis di beranda.
  Future<List<Meal>> recommendedMeals({
    int count = 6,
  }) async {
    final target = count.clamp(1, 10).toInt();

    final uniqueMeals = <String, Meal>{};

    int attempts = 0;

    final maxAttempts = target * 2;

    while (uniqueMeals.length < target && attempts < maxAttempts) {
      final remaining = target - uniqueMeals.length;

      final batchSize = remaining > 3 ? 3 : remaining;

      final availableAttempts = maxAttempts - attempts;

      final requests =
          batchSize > availableAttempts ? availableAttempts : batchSize;

      attempts += requests;

      final responses = await Future.wait<Meal?>(
        List.generate(requests, (index) async {
          try {
            return await randomMeal();
          } catch (error) {
            return null;
          }
        }),
      );

      for (final meal in responses) {
        if (meal != null) {
          uniqueMeals[meal.id] = meal;
        }
      }
    }

    if (uniqueMeals.isEmpty) {
      throw const ApiException(
        'Rekomendasi resep gagal dimuat.',
      );
    }

    return uniqueMeals.values.take(target).toList();
  }

  // Membuka detail resep.
  // Mendukung ID lokal maupun ID dari API.
  Future<Meal> detail(String id) async {
    final mealId = id.trim();

    if (mealId.isEmpty) {
      throw const ApiException(
        'ID resep tidak valid.',
      );
    }

    // Detail resep tambahan.
    if (mealId.startsWith('local_')) {
      final meal = ExtraRecipes.byId(mealId);

      if (meal == null) {
        throw const ApiException(
          'Resep tambahan tidak ditemukan.',
        );
      }

      return meal;
    }

    // Detail resep asli TheMealDB.
    final json = await _get(
      'lookup.php',
      {'i': mealId},
    );

    final meals = _meals(json);

    if (meals.isEmpty) {
      throw const ApiException(
        'Detail resep tidak ditemukan.',
      );
    }

    return meals.first;
  }
}
