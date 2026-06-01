import 'package:flutter/material.dart';

class AppCategory {
  final String name;
  final IconData icon;
  final String type; // 'income' | 'expense' | 'both'

  const AppCategory({
    required this.name,
    required this.icon,
    required this.type,
  });
}

class AppCategories {
  static const expenses = [
    AppCategory(name: 'طعام وشراب', icon: Icons.restaurant_rounded, type: 'expense'),
    AppCategory(name: 'تسوق', icon: Icons.shopping_bag_rounded, type: 'expense'),
    AppCategory(name: 'مواصلات', icon: Icons.directions_car_rounded, type: 'expense'),
    AppCategory(name: 'صحة', icon: Icons.local_hospital_rounded, type: 'expense'),
    AppCategory(name: 'ترفيه', icon: Icons.movie_rounded, type: 'expense'),
    AppCategory(name: 'تعليم', icon: Icons.school_rounded, type: 'expense'),
    AppCategory(name: 'فواتير', icon: Icons.receipt_rounded, type: 'expense'),
    AppCategory(name: 'سكن', icon: Icons.home_rounded, type: 'expense'),
    AppCategory(name: 'ادخار', icon: Icons.savings_rounded, type: 'expense'),
    AppCategory(name: 'أخرى', icon: Icons.more_horiz_rounded, type: 'expense'),
  ];

  static const incomes = [
    AppCategory(name: 'راتب', icon: Icons.work_rounded, type: 'income'),
    AppCategory(name: 'مشاريع', icon: Icons.business_center_rounded, type: 'income'),
    AppCategory(name: 'استثمار', icon: Icons.trending_up_rounded, type: 'income'),
    AppCategory(name: 'هدية', icon: Icons.card_giftcard_rounded, type: 'income'),
    AppCategory(name: 'إيجار', icon: Icons.apartment_rounded, type: 'income'),
    AppCategory(name: 'أخرى', icon: Icons.more_horiz_rounded, type: 'income'),
  ];

  static IconData iconFor(String name) {
    for (final c in [...expenses, ...incomes]) {
      if (c.name == name) return c.icon;
    }
    return Icons.category_rounded;
  }
}
