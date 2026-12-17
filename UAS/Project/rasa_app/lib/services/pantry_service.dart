import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';

class PantryMatch {
  final Meal meal;
  final List<String> available;
  final List<String> missing;

  const PantryMatch({
    required this.meal,
    required this.available,
    required this.missing,
  });

  int get total => available.length + missing.length;

  double get score => total == 0 ? 0 : available.length / total;

  int get percentage => (score * 100).round();
}

class PantryService {
  static const String _host = 'www.themealdb.com';
  static const String _base = '/api/json/v1/1';

  static List<String>? _ingredientCache;

  static DocumentReference<Map<String, dynamic>> _document() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('pantry')
        .doc('ingredients');
  }

  static String normalize(String text) {
    return text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static Future<Map<String, dynamic>> _get(
    String endpoint,
    Map<String, String> parameters,
  ) async {
    final uri = Uri.https(
      _host,
      '$_base/$endpoint',
      parameters,
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil data bahan dari API.',
      );
    }

    final data = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (data is! Map<String, dynamic>) {
      throw Exception('Format data API tidak valid.');
    }

    return data;
  }

  // Membaca bahan makanan milik akun.
  static Future<List<String>> getPantry() async {
    final snapshot = await _document().get();

    final items = List<String>.from(
      snapshot.data()?['items'] as List? ?? [],
    );

    items.sort((a, b) {
      return normalize(a).compareTo(normalize(b));
    });

    return items;
  }

  // Menambahkan bahan tanpa duplikasi.
  static Future<void> addIngredient(String name) async {
    final item = name.trim();

    if (item.isEmpty) return;

    final document = _document();

    await FirebaseFirestore.instance.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(document);

      final items = List<String>.from(
        snapshot.data()?['items'] as List? ?? [],
      );

      final exists = items.any((value) {
        return normalize(value) == normalize(item);
      });

      if (!exists) {
        items.add(item);
      }

      transaction.set(
        document,
        {'items': items},
        SetOptions(merge: true),
      );
    });
  }

  // Menghapus bahan.
  static Future<void> removeIngredient(
    String name,
  ) async {
    await _document().set({
      'items': FieldValue.arrayRemove([name]),
    }, SetOptions(merge: true));
  }

  // Menghapus seluruh bahan.
  static Future<void> clearPantry() async {
    await _document().set({
      'items': <String>[],
    }, SetOptions(merge: true));
  }

  // Daftar bahan dinamis dari TheMealDB.
  static Future<List<String>> getIngredients() async {
    if (_ingredientCache != null) {
      return List<String>.from(_ingredientCache!);
    }

    final json = await _get(
      'list.php',
      {'i': 'list'},
    );

    final rows = json['meals'] as List? ?? [];

    final names = <String>{};

    for (final item in rows) {
      if (item is! Map) continue;

      final name = (item['strIngredient'] ?? '').toString().trim();

      if (name.isNotEmpty) {
        names.add(name);
      }
    }

    final result = names.toList()
      ..sort((a, b) {
        return normalize(a).compareTo(normalize(b));
      });

    _ingredientCache = result;

    return List<String>.from(result);
  }

  // Mengambil detail resep beserta nama bahan asli.
  static Future<PantryMatch?> _calculateMatch(
    String id,
    Set<String> pantry,
  ) async {
    final json = await _get(
      'lookup.php',
      {'i': id},
    );

    final rows = json['meals'] as List? ?? [];

    if (rows.isEmpty || rows.first is! Map) {
      return null;
    }

    final data = Map<String, dynamic>.from(
      rows.first as Map,
    );

    if ((data['strArea'] ?? '').toString().trim().isEmpty) {
      data['strArea'] = data['strCountry'] ?? '';
    }

    final meal = Meal.fromJson(data);

    final available = <String>[];
    final missing = <String>[];

    final checked = <String>{};

    for (int i = 1; i <= 20; i++) {
      final ingredient = (data['strIngredient$i'] ?? '').toString().trim();

      if (ingredient.isEmpty) continue;

      final key = normalize(ingredient);

      if (!checked.add(key)) continue;

      if (pantry.contains(key)) {
        available.add(ingredient);
      } else {
        missing.add(ingredient);
      }
    }

    if (available.isEmpty) return null;

    return PantryMatch(
      meal: meal,
      available: available,
      missing: missing,
    );
  }

  // Mengambil kandidat dan mengurutkan kecocokan.
  static Future<List<PantryMatch>> recommend(
    List<String> ingredients,
  ) async {
    if (ingredients.isEmpty) return [];

    final pantry = ingredients.map(normalize).toSet();

    final candidateHits = <String, int>{};

    // Batasi permintaan API agar aplikasi tidak
    // mengambil terlalu banyak resep sekaligus.
    for (final ingredient in ingredients.take(8)) {
      final json = await _get(
        'filter.php',
        {
          'i': ingredient.trim().replaceAll(' ', '_'),
        },
      );

      final rows = json['meals'] as List? ?? [];
      final seen = <String>{};

      for (final item in rows.take(20)) {
        if (item is! Map) continue;

        final id = (item['idMeal'] ?? '').toString();

        if (id.isEmpty || !seen.add(id)) {
          continue;
        }

        candidateHits[id] = (candidateHits[id] ?? 0) + 1;
      }
    }

    final candidates = candidateHits.entries.toList();

    candidates.sort((a, b) {
      return b.value.compareTo(a.value);
    });

    final ids = candidates.take(24).map((entry) => entry.key).toList();

    final results = <PantryMatch>[];

    // Ambil maksimal empat detail secara bersamaan.
    for (int i = 0; i < ids.length; i += 4) {
      final batch = ids.skip(i).take(4);

      final response = await Future.wait<PantryMatch?>(
        batch.map((id) {
          return _calculateMatch(id, pantry);
        }),
      );

      for (final match in response) {
        if (match != null) {
          results.add(match);
        }
      }
    }

    results.sort((a, b) {
      final comparison = b.score.compareTo(a.score);

      if (comparison != 0) {
        return comparison;
      }

      return b.available.length.compareTo(
        a.available.length,
      );
    });

    return results.take(15).toList();
  }
}
