import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/meal.dart';
import 'auth_service.dart';

class LocalStorage {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static User get _user {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception(
        'Silakan login terlebih dahulu.',
      );
    }

    return user;
  }

  static DocumentReference<Map<String, dynamic>> get _profile {
    return _db.collection('users').doc(_user.uid);
  }

  static CollectionReference<Map<String, dynamic>> get _favorites {
    return _profile.collection('favorites');
  }

  // Mengambil nama profil berdasarkan akun.
  static Future<String> getName() async {
    final snapshot = await _profile.get();

    final data = snapshot.data();

    final name = data?['name']?.toString().trim();

    if (name != null && name.isNotEmpty) {
      return name;
    }

    return _user.displayName ?? 'Sahabat Rasa';
  }

  // Menyimpan nama pengguna.
  static Future<void> saveName(String name) async {
    await AuthService.updateName(name);
  }

  // Mengubah Meal menjadi data Firestore.
  static Map<String, dynamic> mealToMap(Meal meal) {
    return {
      'id': meal.id,
      'name': meal.name,
      'image': meal.image,
      'category': meal.category,
      'area': meal.area,
      'instructions': meal.instructions,
      'ingredients': meal.ingredients,
      'savedAt': FieldValue.serverTimestamp(),
    };
  }

  // Mengubah data Firestore menjadi Meal.
  static Meal mealFromMap(
    Map<String, dynamic> data,
  ) {
    return Meal(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      image: data['image']?.toString() ?? '',
      category: data['category']?.toString() ?? '',
      area: data['area']?.toString() ?? '',
      instructions: data['instructions']?.toString() ?? '',
      ingredients: List<String>.from(
        data['ingredients'] as List? ?? [],
      ),
    );
  }

  // Mengambil daftar resep favorit.
  static Future<List<Meal>> getFavorites() async {
    final snapshot = await _favorites
        .orderBy(
          'savedAt',
          descending: true,
        )
        .get();

    return snapshot.docs.map((doc) {
      return mealFromMap(doc.data());
    }).toList();
  }

  // Memeriksa status favorit.
  static Future<bool> isFavorite(String id) async {
    final snapshot = await _favorites.doc(id).get();

    return snapshot.exists;
  }

  // Menyimpan resep.
  static Future<void> addFavorite(Meal meal) async {
    await _favorites.doc(meal.id).set(
          mealToMap(meal),
          SetOptions(merge: true),
        );
  }

  // Menghapus resep favorit.
  static Future<void> removeFavorite(String id) async {
    await _favorites.doc(id).delete();
  }

  // Menambah atau menghapus favorit.
  static Future<bool> toggleFavorite(Meal meal) async {
    final reference = _favorites.doc(meal.id);

    return _db.runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(reference);

      if (snapshot.exists) {
        transaction.delete(reference);

        return false;
      }

      transaction.set(
        reference,
        mealToMap(meal),
      );

      return true;
    });
  }
}
