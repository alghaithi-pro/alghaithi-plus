import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/providers/account_provider.dart';
import '../../core/constants/app_categories.dart';
import '../../widgets/app_widgets.dart';
import '../transactions/add_transaction_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final txP = context.watch<TransactionProvider>();
    final acP = context.watch<AccountProvider>();
    final fmt = NumberFormat('#,##0.00', 'ar');

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Header
              Row(children: [
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark]),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
                  ),
                ),
                const Spacer(),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text('مرحباً 👋',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const Text.rich(TextSpan(children: [
                    TextSpan(
                        text: 'الغيثي ',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900)),
                    TextSpan(
                        text: 'بلاس',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w900)),
                  ])),
                ]),
              ]),
              const SizedBox(height: 24),

              // Balance Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF1E1040), Color(0xFF13131F)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text('إجمالي الرصيد',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 8),
                  Text(
                    '${fmt.format(acP.totalBalance)} ر.س',
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: _MiniStat(
                        label: 'المصروفات',
                        value: '${fmt.format(txP.totalExpense)} ر.س',
                        color: AppColors.red,
                        icon: Icons.arrow_downward_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStat(
                        label: 'الإيرادات',
                        value: '${fmt.format(txP.totalIncome)} ر.س',
                        color: AppColors.green,
                        icon: Icons.arrow_upward_rounded,
                      ),
                    ),
                  ]),
                ]),
              ),
              const SizedBox(height: 20),

              // Stats row
              Row(children: [
                Expanded(
                  child: StatChip(
                    label: 'الحسابات',
                    value: '${acP.accounts.length}',
                    color: AppColors.blue,
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatChip(
                    label: 'المعاملات',
                    value: '${txP.transactions.length}',
                    color: AppColors.gold,
                    icon: Icons.receipt_long_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatChip(
                    label: 'الصافي',
                    value: '${txP.balance >= 0 ? '+' : ''}${fmt.format(txP.balance)}',
                    color: txP.balance >= 0 ? AppColors.green : AppColors.red,
                    icon: Icons.balance_rounded,
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              // Accounts
              if (acP.accounts.isNotEmpty) ...[
                const SectionHeader(title: 'حساباتي'),
                const SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    itemCount: acP.accounts.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 10),
                    itemBuilder: (ctx, i) {
                      final a = acP.accounts[i];
                      final color = AppColors.categoryColors[
                          a.colorIndex % AppColors.categoryColors.length];
                      return Container(
                        width: 160,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: color.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(a.name,
                                  style: const TextStyle(
                                      color: AppColors.textSecondary, fontSize: 12)),
                              Text('${fmt.format(a.balance)} ${a.currencyCode}',
                                  style: TextStyle(
                                      color: color,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800)),
                            ]),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Recent Transactions
              SectionHeader(
                title: 'آخر المعاملات',
                action: 'عرض الكل',
                onAction: () {},
              ),
              const SizedBox(height: 12),
              if (txP.recent.isEmpty)
                AppCard(
                  child: Center(
                    child: Column(children: const [
                      Icon(Icons.receipt_long_outlined,
                          color: AppColors.textMuted, size: 40),
                      SizedBox(height: 8),
                      Text('لا توجد معاملات بعد',
                          style: TextStyle(color: AppColors.textMuted)),
                    ]),
                  ),
                )
              else
                ...txP.recent.map((t) => _TransactionTile(t: t)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('إضافة',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 14),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(label,
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
      ]),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final dynamic t;
  const _TransactionTile({required this.t});

  @override
  Widget build(BuildContext context) {
    final isIncome = t.type == 'income';
    final color = isIncome ? AppColors.green : AppColors.red;
    final icon = AppCategories.iconFor(t.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            '${isIncome ? '+' : '-'}${t.amount.toStringAsFixed(2)} ${t.currencyCode}',
            style: TextStyle(
                color: color, fontSize: 15, fontWeight: FontWeight.w800),
          ),
          Text(
            DateFormat('dd/MM/yyyy').format(t.date),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
        ]),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(t.category,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          if (t.note.isNotEmpty)
            Text(t.note,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ]),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ]),
    );
  }
}
