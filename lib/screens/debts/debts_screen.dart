import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/debt_provider.dart';
import '../../core/services/currency_service.dart';
import '../../widgets/app_widgets.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dP = context.watch<DebtProvider>();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('الديون والأقساط',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [
        // Summary
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Expanded(child: StatChip(
              label: 'علي (مديون)',
              value: '${dP.totalOwed.toStringAsFixed(0)} ر.س',
              color: AppColors.red,
              icon: Icons.arrow_upward_rounded,
            )),
            const SizedBox(width: 12),
            Expanded(child: StatChip(
              label: 'لي (دائن)',
              value: '${dP.totalLent.toStringAsFixed(0)} ر.س',
              color: AppColors.green,
              icon: Icons.arrow_downward_rounded,
            )),
          ]),
        ),
        Expanded(
          child: dP.debts.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.money_off_rounded,
                        color: AppColors.textMuted, size: 60),
                    const SizedBox(height: 12),
                    const Text('لا توجد ديون مسجلة',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ]),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: dP.debts.length,
                  itemBuilder: (ctx, i) {
                    final d = dP.debts[i];
                    final isOwe = d.type == 'owe';
                    final color = isOwe ? AppColors.red : AppColors.green;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: color.withValues(alpha: 0.2)),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Row(children: [
                          Row(children: [
                            GestureDetector(
                              onTap: () => _showPayDialog(context, d),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppColors.primary.withValues(alpha: 0.3)),
                                ),
                                child: const Text('دفع قسط',
                                    style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => dP.remove(d.id),
                              child: const Icon(Icons.delete_outline_rounded,
                                  color: AppColors.red, size: 18),
                            ),
                          ]),
                          const Spacer(),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isOwe ? 'علي' : 'لي',
                                  style: TextStyle(
                                      color: color,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(d.name,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                            ]),
                            Text('${isOwe ? 'لـ' : 'من'} ${d.creditor}',
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 12)),
                          ]),
                        ]),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: d.progress,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(children: [
                          Text(
                            'الاستحقاق: ${DateFormat('dd/MM/yyyy').format(d.dueDate)}',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 11),
                          ),
                          const Spacer(),
                          Text(
                            'المتبقي: ${d.remaining.toStringAsFixed(2)} ${d.currencyCode}',
                            style: TextStyle(
                                color: color,
                                fontSize: 13,
                                fontWeight: FontWeight.w700),
                          ),
                        ]),
                      ]),
                    );
                  },
                ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  void _showPayDialog(BuildContext context, Debt d) {
    final ctrl = TextEditingController(
        text: d.installmentAmount.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('دفع قسط',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
            textAlign: TextAlign.right),
        content: AppTextField(
          label: 'المبلغ المدفوع',
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          suffixText: d.currencyCode,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              final amount = double.tryParse(ctrl.text) ?? 0;
              if (amount > 0) {
                context.read<DebtProvider>().pay(d, amount);
              }
              Navigator.pop(ctx);
            },
            child: const Text('تأكيد', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final creditorCtrl = TextEditingController();
    final totalCtrl = TextEditingController();
    final installCtrl = TextEditingController();
    String type = 'owe';
    String currency = 'SAR';
    DateTime dueDate = DateTime.now().add(const Duration(days: 30));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('دين / قرض جديد',
              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
              textAlign: TextAlign.right),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Type toggle
              Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => setS(() => type = 'owed'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: type == 'owed'
                          ? AppColors.green.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: type == 'owed' ? AppColors.green : AppColors.border),
                    ),
                    child: Text('لي',
                        style: TextStyle(
                            color: type == 'owed' ? AppColors.green : AppColors.textMuted,
                            fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center),
                  ),
                )),
                const SizedBox(width: 8),
                Expanded(child: GestureDetector(
                  onTap: () => setS(() => type = 'owe'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: type == 'owe'
                          ? AppColors.red.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: type == 'owe' ? AppColors.red : AppColors.border),
                    ),
                    child: Text('علي',
                        style: TextStyle(
                            color: type == 'owe' ? AppColors.red : AppColors.textMuted,
                            fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center),
                  ),
                )),
              ]),
              const SizedBox(height: 12),
              AppTextField(label: 'الاسم', controller: nameCtrl, hint: 'اسم الدين'),
              const SizedBox(height: 12),
              AppTextField(
                  label: type == 'owe' ? 'الدائن (لمن)' : 'المدين (من)',
                  controller: creditorCtrl,
                  hint: 'الاسم'),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'إجمالي المبلغ',
                  controller: totalCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true)),
              const SizedBox(height: 12),
              AppTextField(
                  label: 'مبلغ القسط',
                  controller: installCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true)),
              const SizedBox(height: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('العملة',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: currency,
                      isExpanded: true,
                      dropdownColor: AppColors.card,
                      style: const TextStyle(color: AppColors.textPrimary),
                      icon: const Icon(Icons.expand_more_rounded, color: AppColors.textMuted),
                      items: CurrencyService.supportedCurrencies.keys
                          .map((c) => DropdownMenuItem(
                              value: c, child: Text(c, textAlign: TextAlign.right)))
                          .toList(),
                      onChanged: (v) => setS(() => currency = v!),
                    ),
                  ),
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
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final total = double.tryParse(totalCtrl.text) ?? 0;
                if (name.isEmpty || total <= 0) return;
                context.read<DebtProvider>().add(Debt(
                  id: const Uuid().v4(),
                  name: name,
                  creditor: creditorCtrl.text.trim(),
                  totalAmount: total,
                  paidAmount: 0,
                  installmentAmount: double.tryParse(installCtrl.text) ?? 0,
                  dueDate: dueDate,
                  currencyCode: currency,
                  type: type,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('إضافة', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
