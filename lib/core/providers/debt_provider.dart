import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../database/database_helper.dart';

class DebtProvider extends ChangeNotifier {
  List<Debt> _debts = [];

  List<Debt> get debts => _debts;

  double get totalOwed => _debts
      .where((d) => d.type == 'owe')
      .fold(0, (s, d) => s + d.remaining);

  double get totalLent => _debts
      .where((d) => d.type == 'owed')
      .fold(0, (s, d) => s + d.remaining);

  Future<void> load() async {
    _debts = await DatabaseHelper.instance.getDebts();
    notifyListeners();
  }

  Future<void> add(Debt d) async {
    await DatabaseHelper.instance.insertDebt(d);
    await load();
  }

  Future<void> pay(Debt d, double amount) async {
    d.paidAmount = (d.paidAmount + amount).clamp(0, d.totalAmount);
    await DatabaseHelper.instance.updateDebt(d);
    await load();
  }

  Future<void> remove(String id) async {
    await DatabaseHelper.instance.deleteDebt(id);
    await load();
  }
}
