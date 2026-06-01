import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const _base = 'https://open.er-api.com/v6/latest/';

  static const Map<String, String> supportedCurrencies = {
    'SAR': 'ريال سعودي',
    'USD': 'دولار أمريكي',
    'EUR': 'يورو',
    'GBP': 'جنيه إسترليني',
    'AED': 'درهم إماراتي',
    'KWD': 'دينار كويتي',
    'BHD': 'دينار بحريني',
    'QAR': 'ريال قطري',
    'OMR': 'ريال عماني',
    'JOD': 'دينار أردني',
    'EGP': 'جنيه مصري',
    'JPY': 'ين ياباني',
    'CNY': 'يوان صيني',
    'INR': 'روبية هندية',
    'TRY': 'ليرة تركية',
  };

  static const Map<String, String> currencySymbols = {
    'SAR': 'ر.س',
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'AED': 'د.إ',
    'KWD': 'د.ك',
    'BHD': 'د.ب',
    'QAR': 'ر.ق',
    'OMR': 'ر.ع',
    'JOD': 'د.أ',
    'EGP': 'ج.م',
    'JPY': '¥',
    'CNY': '¥',
    'INR': '₹',
    'TRY': '₺',
  };

  static String symbol(String code) => currencySymbols[code] ?? code;

  Future<Map<String, double>> fetchRates(String base) async {
    try {
      final res = await http
          .get(Uri.parse('$_base$base'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final rates = data['rates'] as Map<String, dynamic>;
        return rates.map((k, v) => MapEntry(k, (v as num).toDouble()));
      }
    } catch (_) {}
    return {};
  }
}
