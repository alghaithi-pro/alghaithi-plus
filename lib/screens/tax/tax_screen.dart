import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/app_widgets.dart';

class TaxScreen extends StatefulWidget {
  const TaxScreen({super.key});
  @override
  State<TaxScreen> createState() => _TaxScreenState();
}

class _TaxScreenState extends State<TaxScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  // VAT
  final _vatAmountCtrl = TextEditingController();
  bool _vatIncluded = false;
  double _vatRate = 15;
  double? _vatResult;
  double? _vatBase;
  double? _vatTax;

  // Zakat
  final _goldCtrl = TextEditingController();
  final _cashCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _receivablesCtrl = TextEditingController();
  final _debtsCtrl = TextEditingController();
  double? _zakatResult;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _vatAmountCtrl.dispose();
    _goldCtrl.dispose();
    _cashCtrl.dispose();
    _stockCtrl.dispose();
    _receivablesCtrl.dispose();
    _debtsCtrl.dispose();
    super.dispose();
  }

  void _calcVat() {
    final amount = double.tryParse(_vatAmountCtrl.text.replaceAll(',', ''));
    if (amount == null) return;
    setState(() {
      if (_vatIncluded) {
        _vatBase = amount / (1 + _vatRate / 100);
        _vatTax = amount - _vatBase!;
        _vatResult = amount;
      } else {
        _vatBase = amount;
        _vatTax = amount * _vatRate / 100;
        _vatResult = amount + _vatTax!;
      }
    });
  }

  void _calcZakat() {
    final gold = double.tryParse(_goldCtrl.text) ?? 0;
    final cash = double.tryParse(_cashCtrl.text) ?? 0;
    final stock = double.tryParse(_stockCtrl.text) ?? 0;
    final recv = double.tryParse(_receivablesCtrl.text) ?? 0;
    final debts = double.tryParse(_debtsCtrl.text) ?? 0;
    final total = gold + cash + stock + recv - debts;
    setState(() {
      _zakatResult = total > 0 ? total * 0.025 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('الضرائب والزكاة',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'ضريبة القيمة المضافة'),
            Tab(text: 'حساب الزكاة'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          // ── VAT ──────────────────────────────────────────────────────
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text('نسبة الضريبة',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(children: [
                    ...[5.0, 10.0, 15.0].map((r) => Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _vatRate = r),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: _vatRate == r
                                ? AppColors.primary.withValues(alpha: 0.15)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: _vatRate == r
                                    ? AppColors.primary
                                    : AppColors.border),
                          ),
                          child: Text('${r.toInt()}%',
                              style: TextStyle(
                                  color: _vatRate == r
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ),
                    )),
                    const Spacer(),
                    Text('${_vatRate.toInt()}%',
                        style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 18,
                            fontWeight: FontWeight.w900)),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Row(children: [
                    Switch(
                      value: _vatIncluded,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) => setState(() => _vatIncluded = v),
                    ),
                    const Spacer(),
                    Text(
                      _vatIncluded ? 'المبلغ شامل الضريبة' : 'المبلغ قبل الضريبة',
                      style: const TextStyle(
                          color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'المبلغ (ر.س)',
                controller: _vatAmountCtrl,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                icon: Icons.attach_money_rounded,
              ),
              const SizedBox(height: 16),
              GradientButton(
                label: 'احسب الضريبة',
                icon: Icons.calculate_rounded,
                onTap: _calcVat,
              ),
              if (_vatResult != null) ...[
                const SizedBox(height: 20),
                _ResultCard(
                  items: [
                    _ResultItem(
                        label: 'المبلغ الأصلي',
                        value: '${_vatBase!.toStringAsFixed(2)} ر.س'),
                    _ResultItem(
                        label: 'الضريبة (${_vatRate.toInt()}%)',
                        value: '${_vatTax!.toStringAsFixed(2)} ر.س',
                        color: AppColors.gold),
                    _ResultItem(
                        label: 'الإجمالي شامل الضريبة',
                        value: '${_vatResult!.toStringAsFixed(2)} ر.س',
                        color: AppColors.green,
                        large: true),
                  ],
                ),
              ],
            ]),
          ),

          // ── Zakat ─────────────────────────────────────────────────────
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              AppCard(
                padding: const EdgeInsets.all(14),
                child: const Text(
                  'تُحسب الزكاة بنسبة 2.5% من الوعاء الزكوي الصافي (الأصول - الديون) بعد بلوغ النصاب',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.7),
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                  label: 'قيمة الذهب والفضة (ر.س)',
                  controller: _goldCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  icon: Icons.monetization_on_rounded),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'النقد والمدخرات البنكية (ر.س)',
                  controller: _cashCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  icon: Icons.account_balance_wallet_rounded),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'الأسهم وعروض التجارة (ر.س)',
                  controller: _stockCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  icon: Icons.trending_up_rounded),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'الذمم المدينة (ر.س)',
                  controller: _receivablesCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  icon: Icons.receipt_long_rounded),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'الديون المستحقة عليك (ر.س)',
                  controller: _debtsCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  icon: Icons.money_off_rounded),
              const SizedBox(height: 16),
              GradientButton(
                label: 'احسب الزكاة',
                icon: Icons.calculate_rounded,
                onTap: _calcZakat,
                colors: const [AppColors.gold, Color(0xFFD97706)],
              ),
              if (_zakatResult != null) ...[
                const SizedBox(height: 20),
                _ResultCard(items: [
                  _ResultItem(
                    label: 'مقدار الزكاة الواجبة',
                    value: '${_zakatResult!.toStringAsFixed(2)} ر.س',
                    color: AppColors.gold,
                    large: true,
                  ),
                ]),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}

class _ResultItem {
  final String label;
  final String value;
  final Color? color;
  final bool large;
  const _ResultItem({
    required this.label,
    required this.value,
    this.color,
    this.large = false,
  });
}

class _ResultCard extends StatelessWidget {
  final List<_ResultItem> items;
  const _ResultCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            Text(
              item.value,
              style: TextStyle(
                color: item.color ?? AppColors.textPrimary,
                fontSize: item.large ? 22 : 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(item.label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
          ]),
        )).toList(),
      ),
    );
  }
}
