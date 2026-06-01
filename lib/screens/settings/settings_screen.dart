import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final String _defaultCurrency = 'SAR';
  bool _notificationsEnabled = true;
  bool _showBalance = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        centerTitle: true,
        title: const Text('الإعدادات',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          // App info
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E1040), Color(0xFF13131F)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: AppColors.primary, size: 32),
              ),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text.rich(TextSpan(children: [
                  TextSpan(
                      text: 'الغيثي ',
                      style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                  TextSpan(
                      text: 'بلاس',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                ])),
                const Text('v1.0.0',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const Text('تطوير فضل الغيثي',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ]),
            ]),
          ),
          const SizedBox(height: 24),

          _SectionLabel(label: 'التفضيلات'),
          const SizedBox(height: 12),

          _SettingTile(
            title: 'العملة الافتراضية',
            subtitle: _defaultCurrency,
            icon: Icons.currency_exchange_rounded,
            onTap: () {},
          ),
          _SettingTile(
            title: 'إظهار الرصيد',
            subtitle: _showBalance ? 'مفعّل' : 'مخفي',
            icon: Icons.visibility_rounded,
            trailing: Switch(
              value: _showBalance,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _showBalance = v),
            ),
          ),
          _SettingTile(
            title: 'الإشعارات',
            subtitle: _notificationsEnabled ? 'مفعّلة' : 'معطّلة',
            icon: Icons.notifications_rounded,
            trailing: Switch(
              value: _notificationsEnabled,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _notificationsEnabled = v),
            ),
          ),
          const SizedBox(height: 24),

          _SectionLabel(label: 'البيانات'),
          const SizedBox(height: 12),

          _SettingTile(
            title: 'تصدير البيانات',
            subtitle: 'تصدير بصيغة CSV',
            icon: Icons.download_rounded,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('قريباً في الإصدار القادم'))),
          ),
          _SettingTile(
            title: 'استيراد كشف الحساب',
            subtitle: 'رفع ملف CSV',
            icon: Icons.upload_rounded,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('قريباً في الإصدار القادم'))),
          ),
          _SettingTile(
            title: 'حذف جميع البيانات',
            subtitle: 'إعادة ضبط المصنع',
            icon: Icons.delete_forever_rounded,
            color: AppColors.red,
            onTap: () => _confirmDelete(context),
          ),
          const SizedBox(height: 24),

          Center(
            child: Text(
              '© 2025 الغيثي بلاس · فضل الغيثي',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ]),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('تأكيد الحذف',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
            textAlign: TextAlign.right),
        content: const Text(
          'هل أنت متأكد من حذف جميع البيانات؟ لا يمكن التراجع عن هذا الإجراء.',
          style: TextStyle(color: AppColors.textSecondary),
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5));
  }
}

class _SettingTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? color;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.color,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          trailing ?? const Icon(Icons.chevron_left_rounded,
              color: AppColors.textMuted, size: 18),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(title,
                style: TextStyle(
                    color: color != null ? c : AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            Text(subtitle,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ]),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: c, size: 18),
          ),
        ]),
      ),
    );
  }
}
