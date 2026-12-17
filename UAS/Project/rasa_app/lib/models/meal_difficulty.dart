import 'package:flutter/material.dart';
import 'meal.dart';

enum MealDifficulty {
  easy,
  medium,
  hard,
}

extension MealDifficultyInfo on MealDifficulty {
  String get label {
    switch (this) {
      case MealDifficulty.easy:
        return 'Mudah';
      case MealDifficulty.medium:
        return 'Sedang';
      case MealDifficulty.hard:
        return 'Sulit';
    }
  }

  Color get color {
    switch (this) {
      case MealDifficulty.easy:
        return const Color(0xFF278143);
      case MealDifficulty.medium:
        return const Color(0xFFA87500);
      case MealDifficulty.hard:
        return const Color(0xFFC0392B);
    }
  }

  Color get backgroundColor {
    switch (this) {
      case MealDifficulty.easy:
        return const Color(0xFFE2F2E4);
      case MealDifficulty.medium:
        return const Color(0xFFFFF0C2);
      case MealDifficulty.hard:
        return const Color(0xFFFCE0DE);
    }
  }

  IconData get icon {
    switch (this) {
      case MealDifficulty.easy:
        return Icons.sentiment_satisfied_alt;
      case MealDifficulty.medium:
        return Icons.restaurant_menu;
      case MealDifficulty.hard:
        return Icons.local_fire_department;
    }
  }

  String get description {
    switch (this) {
      case MealDifficulty.easy:
        return 'Cocok untuk pemula.';
      case MealDifficulty.medium:
        return 'Membutuhkan persiapan lebih.';
      case MealDifficulty.hard:
        return 'Bahan atau instruksi lebih kompleks.';
    }
  }
}

MealDifficulty? calculateDifficulty(Meal meal) {
  final instructions = meal.instructions.trim();

  // Data filter API terkadang tidak memiliki
  // informasi bahan dan instruksi lengkap.
  if (meal.ingredients.isEmpty || instructions.isEmpty) {
    return null;
  }

  final ingredientCount = meal.ingredients.length;

  final wordCount = instructions
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .length;

  if (ingredientCount <= 7 && wordCount <= 100) {
    return MealDifficulty.easy;
  }

  if (ingredientCount <= 12 && wordCount <= 250) {
    return MealDifficulty.medium;
  }

  return MealDifficulty.hard;
}
