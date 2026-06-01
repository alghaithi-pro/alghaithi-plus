import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_categories.dart';
import '../../core/models/app_models.dart';
import '../../core/providers/budget_provider.dart';
import '../../core/providers/transaction_provider.dart';
import '../../widgets/app_widgets.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budP = context.watch<BudgetProvider>();
    final txP = context.watch<TransactionProvider>();
    final catData = txP.expenseByCategory();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'ميزانية ${_monthName(budP.month)} ${budP.year}',
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
      ),
      body: budP.budgets.isEmpty
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.pie_chart_outline_rounded,
                    color: AppColors.textMuted, size: 60),
                const SizedBox(height: 12),
                const Text('لا توجد ميزانيات',
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                GradientButton(
                  label: 'إضافة ميزانية',
                  icon: Icons.add_rounded,
                  onTap: () => _showAdd(context),
                ),
              ]),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: budP.budgets.length,
              itemBuilder: (ctx, i) {
                final b = budP.budgets[i];
                final spent = catData[b.category] ?? 0;
                final pct = b.amount > 0 ? (spent / b.amount).clamp(0.0, 1.0) : 0.0;
                final over = spent > b.amount;
                final color = over ? AppColors.red : AppColors.green;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Row(children: [
                      GestureDetector(
                        onTap: () => budP.remove(b.id),
                        child: const Icon(Icons.delete_outline_rounded,
                            color: AppColors.red, size: 18),
                      ),
                      const Spacer(),
                      Icon(AppCategories.iconFor(b.category),
                          color: AppColors.primary, size: 18),
                      const SizedBox(width: 8),
                      Text(b.category,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Text(
                        over ? 'تجاوز الميزانية!' : 'ضمن الميزانية',
                        style: TextStyle(
                            color: color, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        '${spent.toStringAsFixed(0)} / ${b.amount.toStringAsFixed(0)} ر.س',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: AppColors.border,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 8,
                      ),
                    ),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAdd(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  String _monthName(int m) {
    const names = [
      '', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return names[m];
  }

  void _showAdd(BuildContext context) {
    String category = AppCategories.expenses.first.name;
    final amtCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('ميزانية جديدة',
              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
              textAlign: TextAlign.right),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('الفئة',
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
                    value: category,
                    isExpanded: true,
                    dropdownColor: AppColors.card,
                    style: const TextStyle(color: AppColors.textPrimary),
                    icon: const Icon(Icons.expand_more_rounded, color: AppColors.textMuted),
                    items: AppCategories.expenses.map((c) => DropdownMenuItem(
                      value: c.name,
                      child: Text(c.name, textAlign: TextAlign.right),
                    )).toList(),
                    onChanged: (v) => setS(() => category = v!),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            AppTextField(
              label: 'المبلغ المخصص (ر.س)',
              controller: amtCtrl,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () {
                final amount = double.tryParse(amtCtrl.text) ?? 0;
                if (amount <= 0) return;
                final now = DateTime.now();
                context.read<BudgetProvider>().save(Budget(
                  id: const Uuid().v4(),
                  category: category,
                  amount: amount,
                  month: now.month,
                  year: now.year,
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
