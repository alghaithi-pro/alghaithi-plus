import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/providers/transaction_provider.dart';
import '../core/providers/account_provider.dart';
import '../core/providers/budget_provider.dart';
import '../core/providers/debt_provider.dart';
import 'dashboard/dashboard_screen.dart';
import 'transactions/transactions_screen.dart';
import 'reports/reports_screen.dart';
import 'currency/currency_screen.dart';
import 'tax/tax_screen.dart';
import 'budget/budget_screen.dart';
import 'accounts/accounts_screen.dart';
import 'debts/debts_screen.dart';
import 'settings/settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  final _screens = const [
    DashboardScreen(),
    TransactionsScreen(),
    ReportsScreen(),
    CurrencyScreen(),
    TaxScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final acP = context.read<AccountProvider>();
      final txP = context.read<TransactionProvider>();
      final budP = context.read<BudgetProvider>();
      final dP = context.read<DebtProvider>();
      acP.load().then((_) => txP.load()).then((_) => budP.load()).then((_) => dP.load());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      drawer: _AppDrawer(
        onNav: (index) {
          Navigator.pop(context);
          if (index == -1) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AccountsScreen()));
          } else if (index == -2) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const DebtsScreen()));
          } else if (index == -3) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const BudgetScreen()));
          } else if (index == -4) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()));
          } else {
            setState(() => _selectedIndex = index);
          }
        },
        currentIndex: _selectedIndex,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) => setState(() => _selectedIndex = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          selectedLabelStyle: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_rounded), label: 'المعاملات'),
            BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_rounded), label: 'التقارير'),
            BottomNavigationBarItem(
                icon: Icon(Icons.currency_exchange_rounded), label: 'العملات'),
            BottomNavigationBarItem(
                icon: Icon(Icons.calculate_rounded), label: 'الضرائب'),
          ],
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final void Function(int) onNav;
  final int currentIndex;

  const _AppDrawer({required this.onNav, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1E1040), Color(0xFF13131F)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: AppColors.primary, size: 26),
              ),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: const [
                Text.rich(TextSpan(children: [
                  TextSpan(
                      text: 'الغيثي ',
                      style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w900)),
                  TextSpan(
                      text: 'بلاس',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.w900)),
                ])),
                Text('تطبيق مالي متكامل',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ]),
            ]),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _NavItem(
                    icon: Icons.home_rounded,
                    label: 'الرئيسية',
                    selected: currentIndex == 0,
                    onTap: () => onNav(0)),
                _NavItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'المعاملات',
                    selected: currentIndex == 1,
                    onTap: () => onNav(1)),
                _NavItem(
                    icon: Icons.bar_chart_rounded,
                    label: 'التقارير',
                    selected: currentIndex == 2,
                    onTap: () => onNav(2)),
                _NavItem(
                    icon: Icons.currency_exchange_rounded,
                    label: 'العملات وأسعار الصرف',
                    selected: currentIndex == 3,
                    onTap: () => onNav(3)),
                _NavItem(
                    icon: Icons.calculate_rounded,
                    label: 'الضرائب والزكاة',
                    selected: currentIndex == 4,
                    onTap: () => onNav(4)),
                const Divider(color: AppColors.border, height: 24),
                _NavItem(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'الحسابات',
                    onTap: () => onNav(-1)),
                _NavItem(
                    icon: Icons.money_off_rounded,
                    label: 'الديون والأقساط',
                    onTap: () => onNav(-2)),
                _NavItem(
                    icon: Icons.pie_chart_rounded,
                    label: 'الميزانية',
                    onTap: () => onNav(-3)),
                const Divider(color: AppColors.border, height: 24),
                _NavItem(
                    icon: Icons.settings_rounded,
                    label: 'الإعدادات',
                    onTap: () => onNav(-4)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('v1.0.0 · © 2025 فضل الغيثي',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                textAlign: TextAlign.center),
          ),
        ]),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
              : null,
        ),
        child: Row(children: [
          const Icon(Icons.chevron_left_rounded,
              color: AppColors.textMuted, size: 16),
          const Spacer(),
          Text(label,
              style: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          Icon(icon,
              color: selected ? AppColors.primary : AppColors.textMuted,
              size: 20),
        ]),
      ),
    );
  }
}
