import 'package:flutter/material.dart';
import '../services/currency_service.dart';

class CurrencyProvider extends ChangeNotifier {
  final _service = CurrencyService();
  Map<String, double> _rates = {};
  String _base = 'SAR';
  bool _loading = false;
  String? _error;

  Map<String, double> get rates => _rates;
  String get base => _base;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchRates([String? base]) async {
    _base = base ?? _base;
    _loading = true;
    _error = null;
    notifyListeners();
    final r = await _service.fetchRates(_base);
    if (r.isEmpty) {
      _error = 'تعذّر جلب أسعار الصرف';
    } else {
      _rates = r;
    }
    _loading = false;
    notifyListeners();
  }

  double convert(double amount, String from, String to) {
    if (from == to) return amount;
    if (_rates.isEmpty) return amount;
    final toBase = _rates[from] != null ? amount / _rates[from]! : amount;
    return toBase * (_rates[to] ?? 1.0);
  }
}
