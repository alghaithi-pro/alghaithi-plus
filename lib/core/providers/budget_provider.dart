import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../database/database_helper.dart';

class BudgetProvider extends ChangeNotifier {
  List<Budget> _budgets = [];
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  List<Budget> get budgets => _budgets;
  int get month => _month;
  int get year => _year;

  Future<void> load([int? month, int? year]) async {
    _month = month ?? _month;
    _year = year ?? _year;
    _budgets =
        await DatabaseHelper.instance.getBudgets(_month, _year);
    notifyListeners();
  }

  Future<void> save(Budget b) async {
    await DatabaseHelper.instance.saveBudget(b);
    await load();
  }

  Future<void> remove(String id) async {
    await DatabaseHelper.instance.deleteBudget(id);
    await load();
  }
}
