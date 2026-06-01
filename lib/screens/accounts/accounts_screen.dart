import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/account_provider.dart';
import '../../core/services/currency_service.dart';
import '../../widgets/app_widgets.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final acP = context.watch<AccountProvider>();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('الحسابات',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.primary),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: acP.accounts.isEmpty
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.account_balance_wallet_outlined,
                    color: AppColors.textMuted, size: 60),
                const SizedBox(height: 12),
                const Text('لا توجد حسابات',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                const SizedBox(height: 16),
                GradientButton(
                  label: 'إضافة حساب',
                  icon: Icons.add_rounded,
                  onTap: () => _showAddDialog(context),
                ),
              ]),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: acP.accounts.length,
              itemBuilder: (ctx, i) {
                final a = acP.accounts[i];
                final color = AppColors.categoryColors[
                    a.colorIndex % AppColors.categoryColors.length];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: color.withValues(alpha: 0.2)),
                  ),
                  child: Row(children: [
                    PopupMenuButton(
                      icon: const Icon(Icons.more_vert_rounded,
                          color: AppColors.textMuted, size: 18),
                      color: AppColors.card,
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          onTap: () => acP.remove(a.id),
                          child: const Row(children: [
                            Icon(Icons.delete_outline_rounded,
                                color: AppColors.red, size: 16),
                            SizedBox(width: 8),
                            Text('حذف', style: TextStyle(color: AppColors.red)),
                          ]),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(a.name,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(_typeLabel(a.type),
                          style: TextStyle(color: color, fontSize: 12)),
                      const SizedBox(height: 8),
                      Text(
                        '${a.balance.toStringAsFixed(2)} ${a.currencyCode}',
                        style: TextStyle(
                            color: a.balance >= 0 ? AppColors.green : AppColors.red,
                            fontSize: 20,
                            fontWeight: FontWeight.w900),
                      ),
                    ]),
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_typeIcon(a.type), color: color, size: 24),
                    ),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'bank': return 'حساب بنكي';
      case 'card': return 'بطاقة ائتمانية';
      case 'savings': return 'مدخرات';
      default: return 'نقدي';
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'bank': return Icons.account_balance_rounded;
      case 'card': return Icons.credit_card_rounded;
      case 'savings': return Icons.savings_rounded;
      default: return Icons.wallet_rounded;
    }
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final balanceCtrl = TextEditingController();
    String type = 'cash';
    String currency = 'SAR';
    int colorIdx = 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('حساب جديد',
              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
              textAlign: TextAlign.right),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AppTextField(
                label: 'اسم الحساب',
                controller: nameCtrl,
                hint: 'مثال: محفظتي',
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'الرصيد الابتدائي',
                controller: balanceCtrl,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              _LabeledDropdownD<String>(
                label: 'النوع',
                value: type,
                items: const ['cash', 'bank', 'card', 'savings'],
                labelFor: (t) {
                  switch (t) {
                    case 'bank': return 'بنكي';
                    case 'card': return 'بطاقة';
                    case 'savings': return 'مدخرات';
                    default: return 'نقدي';
                  }
                },
                onChanged: (v) => setS(() => type = v!),
              ),
              const SizedBox(height: 12),
              _LabeledDropdownD<String>(
                label: 'العملة',
                value: currency,
                items: CurrencyService.supportedCurrencies.keys.toList(),
                labelFor: (c) => c,
                onChanged: (v) => setS(() => currency = v!),
              ),
              const SizedBox(height: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('اللون',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: List.generate(AppColors.categoryColors.length, (i) {
                    return GestureDetector(
                      onTap: () => setS(() => colorIdx = i),
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.categoryColors[i],
                          shape: BoxShape.circle,
                          border: colorIdx == i
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                        ),
                      ),
                    );
                  }),
                ),
              ]),
            ]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final balance =
                    double.tryParse(balanceCtrl.text.replaceAll(',', '')) ?? 0.0;
                context.read<AccountProvider>().add(AppAccount(
                  id: const Uuid().v4(),
                  name: name,
                  type: type,
                  balance: balance,
                  currencyCode: currency,
                  colorIndex: colorIdx,
                ));
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('إضافة', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledDropdownD<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) labelFor;
  final void Function(T?) onChanged;

  const _LabeledDropdownD({
    required this.label,
    required this.value,
    required this.items,
    required this.labelFor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Text(label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            dropdownColor: AppColors.card,
            style: const TextStyle(color: AppColors.textPrimary),
            icon: const Icon(Icons.expand_more_rounded, color: AppColors.textMuted),
            items: items.map((item) => DropdownMenuItem<T>(
              value: item,
              child: Text(labelFor(item), textAlign: TextAlign.right),
            )).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    ]);
  }
}
