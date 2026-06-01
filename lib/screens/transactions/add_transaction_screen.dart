import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_categories.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/providers/account_provider.dart';
import '../../core/services/currency_service.dart';
import '../../widgets/app_widgets.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  String _type = 'expense';
  String? _category;
  String? _accountId;
  String _currency = 'SAR';
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;

  List<AppCategory> get _cats =>
      _type == 'income' ? AppCategories.incomes : AppCategories.expenses;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accounts = context.read<AccountProvider>().accounts;
      if (accounts.isNotEmpty) {
        setState(() => _accountId = accounts.first.id);
      }
      setState(() => _category = _cats.first.name);
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مبلغاً صحيحاً')));
      return;
    }
    if (_accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر حساباً')));
      return;
    }
    setState(() => _saving = true);
    final t = AppTransaction(
      id: const Uuid().v4(),
      amount: amount,
      type: _type,
      category: _category ?? _cats.first.name,
      accountId: _accountId!,
      currencyCode: _currency,
      date: _date,
      note: _noteCtrl.text.trim(),
    );
    final txP = context.read<TransactionProvider>();
    final acP = context.read<AccountProvider>();
    await txP.add(t);
    await acP.load();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<AccountProvider>().accounts;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: const Text('معاملة جديدة',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textSecondary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          // Type toggle
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              Expanded(child: _TypeBtn(
                label: 'مصروف',
                icon: Icons.arrow_downward_rounded,
                selected: _type == 'expense',
                color: AppColors.red,
                onTap: () => setState(() {
                  _type = 'expense';
                  _category = AppCategories.expenses.first.name;
                }),
              )),
              Expanded(child: _TypeBtn(
                label: 'إيراد',
                icon: Icons.arrow_upward_rounded,
                selected: _type == 'income',
                color: AppColors.green,
                onTap: () => setState(() {
                  _type = 'income';
                  _category = AppCategories.incomes.first.name;
                }),
              )),
            ]),
          ),
          const SizedBox(height: 20),

          // Amount
          AppTextField(
            label: 'المبلغ',
            controller: _amountCtrl,
            hint: '0.00',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            icon: Icons.attach_money_rounded,
            suffixText: _currency,
          ),
          const SizedBox(height: 16),

          // Currency
          _LabeledDropdown<String>(
            label: 'العملة',
            value: _currency,
            items: CurrencyService.supportedCurrencies.keys.toList(),
            labelFor: (c) => '$c — ${CurrencyService.supportedCurrencies[c]}',
            onChanged: (v) => setState(() => _currency = v!),
          ),
          const SizedBox(height: 16),

          // Category
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('الفئة',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: _cats.map((c) {
                final sel = _category == c.name;
                return GestureDetector(
                  onTap: () => setState(() => _category = c.name),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox(width: 6),
                      Text(c.name,
                          style: TextStyle(
                              color: sel ? AppColors.primary : AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Icon(c.icon,
                          size: 16,
                          color: sel ? AppColors.primary : AppColors.textMuted),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ]),
          const SizedBox(height: 16),

          // Account
          if (accounts.isNotEmpty)
            _LabeledDropdown<String>(
              label: 'الحساب',
              value: _accountId ?? accounts.first.id,
              items: accounts.map((a) => a.id).toList(),
              labelFor: (id) => accounts.firstWhere((a) => a.id == id).name,
              onChanged: (v) => setState(() => _accountId = v!),
            ),
          const SizedBox(height: 16),

          // Date
          GestureDetector(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                builder: (ctx, child) => Theme(
                  data: ThemeData.dark().copyWith(
                    colorScheme: const ColorScheme.dark(primary: AppColors.primary),
                  ),
                  child: child!,
                ),
              );
              if (d != null) setState(() => _date = d);
            },
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('التاريخ',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_today_rounded,
                      color: AppColors.textMuted, size: 16),
                  const Spacer(),
                  Text(
                    '${_date.day}/${_date.month}/${_date.year}',
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          // Note
          AppTextField(
            label: 'ملاحظة (اختياري)',
            controller: _noteCtrl,
            hint: 'أضف ملاحظة...',
            icon: Icons.notes_rounded,
          ),
          const SizedBox(height: 28),

          // Save button
          GradientButton(
            label: _saving ? 'جاري الحفظ...' : 'حفظ المعاملة',
            icon: Icons.save_rounded,
            onTap: _saving ? null : _save,
            colors: _type == 'income'
                ? [AppColors.green, AppColors.greenDark]
                : [AppColors.primary, AppColors.primaryDark],
          ),
        ]),
      ),
    );
  }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeBtn({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: selected ? Border.all(color: color.withValues(alpha: 0.4)) : null,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: selected ? color : AppColors.textMuted, size: 18),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(
                  color: selected ? color : AppColors.textMuted,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class _LabeledDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> items;
  final String Function(T) labelFor;
  final void Function(T?) onChanged;

  const _LabeledDropdown({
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
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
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
