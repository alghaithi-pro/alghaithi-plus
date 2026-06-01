import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../database/database_helper.dart';

class AccountProvider extends ChangeNotifier {
  List<AppAccount> _accounts = [];

  List<AppAccount> get accounts => _accounts;

  double get totalBalance =>
      _accounts.fold(0, (s, a) => s + a.balance);

  AppAccount? getById(String id) {
    try {
      return _accounts.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    _accounts = await DatabaseHelper.instance.getAccounts();
    notifyListeners();
  }

  Future<void> add(AppAccount a) async {
    await DatabaseHelper.instance.insertAccount(a);
    await load();
  }

  Future<void> update(AppAccount a) async {
    await DatabaseHelper.instance.updateAccount(a);
    await load();
  }

  Future<void> remove(String id) async {
    await DatabaseHelper.instance.deleteAccount(id);
    await load();
  }
}
