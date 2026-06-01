import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/currency_provider.dart';
import '../../core/services/currency_service.dart';
import '../../widgets/app_widgets.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});
  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _amountCtrl = TextEditingController(text: '1');
  String _from = 'SAR';
  String _to = 'USD';

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CurrencyProvider>().fetchRates('SAR');
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cP = context.watch<CurrencyProvider>();
    final currencies = CurrencyService.supportedCurrencies.keys.toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('العملات وأسعار الصرف',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'محول العملات'),
            Tab(text: 'أسعار الصرف'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          // ── Converter ───────────────────────────────────────────────
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              AppTextField(
                label: 'المبلغ',
                controller: _amountCtrl,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                icon: Icons.attach_money_rounded,
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _CurrencyDrop(
                  label: 'إلى',
                  value: _to,
                  items: currencies,
                  onChanged: (v) => setState(() => _to = v!),
                )),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => setState(() {
                    final tmp = _from;
                    _from = _to;
                    _to = tmp;
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: const Icon(Icons.swap_horiz_rounded,
                        color: AppColors.primary, size: 22),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _CurrencyDrop(
                  label: 'من',
                  value: _from,
                  items: currencies,
                  onChanged: (v) => setState(() => _from = v!),
                )),
              ]),
              const SizedBox(height: 24),
              if (cP.loading)
                const Center(child: CircularProgressIndicator(color: AppColors.primary))
              else
                Builder(builder: (_) {
                  final amount =
                      double.tryParse(_amountCtrl.text.replaceAll(',', '')) ?? 0;
                  final result = cP.convert(amount, _from, _to);
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E1040), Color(0xFF13131F)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Column(children: [
                      Text(
                        '${amount.toStringAsFixed(2)} ${CurrencyService.symbol(_from)}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textMuted),
                      Text(
                        '${result.toStringAsFixed(4)} ${CurrencyService.symbol(_to)}',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 32,
                            fontWeight: FontWeight.w900),
                        textAlign: TextAlign.center,
                      ),
                    ]),
                  );
                }),
              const SizedBox(height: 16),
              GradientButton(
                label: 'تحديث الأسعار',
                icon: Icons.refresh_rounded,
                onTap: () => cP.fetchRates('SAR'),
              ),
            ]),
          ),

          // ── Rates Table ──────────────────────────────────────────────
          cP.loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary))
              : cP.error != null
                  ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.wifi_off_rounded,
                          color: AppColors.textMuted, size: 48),
                      const SizedBox(height: 12),
                      Text(cP.error!,
                          style: const TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      GradientButton(
                          label: 'إعادة المحاولة',
                          onTap: () => cP.fetchRates('SAR')),
                    ]))
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: CurrencyService.supportedCurrencies.length,
                      itemBuilder: (ctx, i) {
                        final code =
                            CurrencyService.supportedCurrencies.keys.elementAt(i);
                        final name =
                            CurrencyService.supportedCurrencies[code]!;
                        final rate = cP.rates[code];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(children: [
                            Text(
                              rate != null
                                  ? rate.toStringAsFixed(4)
                                  : '—',
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800),
                            ),
                            const Spacer(),
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(code,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                              Text(name,
                                  style: const TextStyle(
                                      color: AppColors.textMuted, fontSize: 11)),
                            ]),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(CurrencyService.symbol(code),
                                  style: const TextStyle(
                                      color: AppColors.textSecondary, fontSize: 13)),
                            ),
                          ]),
                        );
                      },
                    ),
        ],
      ),
    );
  }
}

class _CurrencyDrop extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final void Function(String?) onChanged;

  const _CurrencyDrop({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Text(label,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: AppColors.card,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            icon: const Icon(Icons.expand_more_rounded,
                color: AppColors.textMuted, size: 18),
            items: items.map((c) => DropdownMenuItem(
              value: c,
              child: Text(c, textAlign: TextAlign.right),
            )).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    ]);
  }
}
