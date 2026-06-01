import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../database/database_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<AppTransaction> _transactions = [];

  List<AppTransaction> get transactions => _transactions;

  List<AppTransaction> get recent => _transactions.take(10).toList();

  double get totalIncome => _transactions
      .where((t) => t.type == 'income')
      .fold(0, (s, t) => s + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == 'expense')
      .fold(0, (s, t) => s + t.amount);

  double get balance => totalIncome - totalExpense;

  Map<String, double> expenseByCategory() {
    final map = <String, double>{};
    for (final t in _transactions.where((t) => t.type == 'expense')) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  List<double> monthlyExpenses() {
    final now = DateTime.now();
    final result = List<double>.filled(6, 0);
    for (var i = 0; i < 6; i++) {
      final month = DateTime(now.year, now.month - i);
      result[5 - i] = _transactions
          .where((t) =>
              t.type == 'expense' &&
              t.date.year == month.year &&
              t.date.month == month.month)
          .fold(0, (s, t) => s + t.amount);
    }
    return result;
  }

  Future<void> load() async {
    _transactions = await DatabaseHelper.instance.getTransactions();
    notifyListeners();
  }

  Future<void> add(AppTransaction t) async {
    await DatabaseHelper.instance.insertTransaction(t);
    await load();
  }

  Future<void> remove(AppTransaction t) async {
    await DatabaseHelper.instance.deleteTransaction(t);
    await load();
  }
}
