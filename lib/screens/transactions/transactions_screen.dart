import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_categories.dart';
import '../../core/providers/transaction_provider.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _filter = 'all'; // all | income | expense

  @override
  Widget build(BuildContext context) {
    final txP = context.watch<TransactionProvider>();
    final txs = txP.transactions.where((t) {
      if (_filter == 'all') return true;
      return t.type == _filter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('المعاملات',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [
        // Filter chips
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            _FilterChip(label: 'الكل', value: 'all', current: _filter,
                onTap: () => setState(() => _filter = 'all')),
            const SizedBox(width: 8),
            _FilterChip(label: 'الإيرادات', value: 'income', current: _filter,
                color: AppColors.green,
                onTap: () => setState(() => _filter = 'income')),
            const SizedBox(width: 8),
            _FilterChip(label: 'المصروفات', value: 'expense', current: _filter,
                color: AppColors.red,
                onTap: () => setState(() => _filter = 'expense')),
          ]),
        ),
        Expanded(
          child: txs.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: const [
                    Icon(Icons.receipt_long_outlined,
                        color: AppColors.textMuted, size: 60),
                    SizedBox(height: 12),
                    Text('لا توجد معاملات',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                  ]),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: txs.length,
                  itemBuilder: (ctx, i) {
                    final t = txs[i];
                    final isIncome = t.type == 'income';
                    final color = isIncome ? AppColors.green : AppColors.red;
                    return Dismissible(
                      key: Key(t.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppColors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        child: const Icon(Icons.delete_outline_rounded,
                            color: AppColors.red),
                      ),
                      onDismissed: (_) =>
                          context.read<TransactionProvider>().remove(t),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                              '${isIncome ? '+' : '-'}${t.amount.toStringAsFixed(2)} ${t.currencyCode}',
                              style: TextStyle(
                                  color: color,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800),
                            ),
                            Text(
                              DateFormat('dd/MM/yyyy').format(t.date),
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 11),
                            ),
                          ]),
                          const Spacer(),
                          Column(crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                            Text(t.category,
                                style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                            if (t.note.isNotEmpty)
                              Text(t.note,
                                  style: const TextStyle(
                                      color: AppColors.textMuted, fontSize: 11)),
                          ]),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(AppCategories.iconFor(t.category),
                                color: color, size: 18),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final String current;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.current,
    this.color = AppColors.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sel = value == current;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: sel ? color.withValues(alpha: 0.15) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sel ? color : AppColors.border),
        ),
        child: Text(label,
            style: TextStyle(
                color: sel ? color : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}
