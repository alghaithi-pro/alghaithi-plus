import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/providers/transaction_provider.dart';
import '../../widgets/app_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final txP = context.watch<TransactionProvider>();
    final catData = txP.expenseByCategory();
    final monthly = txP.monthlyExpenses();
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('التقارير',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          // Summary Cards
          Row(children: [
            Expanded(child: _SummaryCard(
              title: 'الإيرادات',
              amount: txP.totalIncome,
              color: AppColors.green,
              icon: Icons.arrow_upward_rounded,
            )),
            const SizedBox(width: 12),
            Expanded(child: _SummaryCard(
              title: 'المصروفات',
              amount: txP.totalExpense,
              color: AppColors.red,
              icon: Icons.arrow_downward_rounded,
            )),
          ]),
          const SizedBox(height: 12),
          _SummaryCard(
            title: 'الصافي',
            amount: txP.balance,
            color: txP.balance >= 0 ? AppColors.green : AppColors.red,
            icon: Icons.balance_rounded,
            fullWidth: true,
          ),
          const SizedBox(height: 24),

          // Pie Chart - expenses by category
          if (catData.isNotEmpty) ...[
            const SectionHeader(title: 'المصروفات حسب الفئة'),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (e, resp) {
                          setState(() {
                            if (!e.isInterestedForInteractions ||
                                resp == null ||
                                resp.touchedSection == null) {
                              _touchedIndex = -1;
                              return;
                            }
                            _touchedIndex =
                                resp.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),
                      sectionsSpace: 2,
                      centerSpaceRadius: 50,
                      sections: catData.entries.toList().asMap().entries.map((e) {
                        final i = e.key;
                        final entry = e.value;
                        final color = AppColors.categoryColors[
                            i % AppColors.categoryColors.length];
                        final pct =
                            txP.totalExpense > 0 ? entry.value / txP.totalExpense * 100 : 0;
                        final isTouched = i == _touchedIndex;
                        return PieChartSectionData(
                          value: entry.value,
                          color: color,
                          radius: isTouched ? 65 : 55,
                          title: '${pct.toStringAsFixed(0)}%',
                          titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700),
                          badgeWidget: isTouched
                              ? Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.card,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: color),
                                  ),
                                  child: Text(entry.key,
                                      style: TextStyle(color: color, fontSize: 10)),
                                )
                              : null,
                          badgePositionPercentageOffset: 1.2,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: catData.entries.toList().asMap().entries.map((e) {
                    final color = AppColors.categoryColors[
                        e.key % AppColors.categoryColors.length];
                    return Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(e.value.key,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12)),
                      const SizedBox(width: 6),
                      Container(
                          width: 10, height: 10,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    ]);
                  }).toList(),
                ),
              ]),
            ),
            const SizedBox(height: 24),
          ],

          // Bar Chart - monthly expenses
          const SectionHeader(title: 'المصروفات الشهرية (6 أشهر)'),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final m = DateTime(now.year, now.month - (5 - v.toInt()));
                          return Text(
                            DateFormat('MMM', 'ar').format(m),
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 10),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: monthly.asMap().entries.map((e) {
                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value,
                          gradient: const LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [AppColors.primaryDark, AppColors.primary],
                          ),
                          width: 22,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6)),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final IconData icon;
  final bool fullWidth;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 22),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(title, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          Text(
            '${amount.toStringAsFixed(2)} ر.س',
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ]),
      ]),
    );
  }
}
