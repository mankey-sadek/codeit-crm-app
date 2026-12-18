import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/brand_system.dart';
import '../core/obj.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../ui/data.dart';
import '../ui/kit.dart';
import '../ui/forms.dart' show confirm;

/// Every module the signed-in person can open, grouped like the web sidebar.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const groups =
      <(String, List<(String screen, String icon, String label, String path)>)>[
        (
          'المبيعات',
          [
            ('leads', 'chart', 'الفرص', '/leads'),
            ('activities', 'calendar', 'الأجندة', '/activities'),
            ('persons', 'users', 'العملاء', '/persons'),
            ('organizations', 'database', 'الشركات', '/organizations'),
            ('quotes', 'invoice', 'عروض الأسعار', '/quotes'),
            ('products', 'folder', 'المنتجات', '/products'),
          ],
        ),
        (
          'الشغل',
          [
            ('projects', 'branch', 'المشاريع', '/projects'),
            ('team_tasks', 'tasks', 'المهام', '/tasks'),
            ('tickets', 'bug', 'التذاكر', '/tickets'),
            ('support_packages', 'clock', 'باقات الدعم', '/support-packages'),
            ('invoices', 'invoice', 'الفواتير', '/invoices'),
            ('mail', 'bell', 'البريد', '/mail'),
          ],
        ),
        (
          'الفريق',
          [
            ('hr_employees', 'staff', 'الموظفين', '/hr/employees'),
            ('hr_attendance', 'clock', 'الحضور', '/hr/attendance'),
            ('hr_leaves', 'calendar', 'الإجازات', '/hr/leaves'),
            ('hr_payroll', 'chart', 'المرتبات', '/hr/payroll'),
            ('careers', 'users', 'التوظيف', '/careers'),
            ('chat_monitor', 'shield', 'متابعة الشات', '/chat/monitor'),
          ],
        ),
        ('النظام', [('settings', 'gear', 'إعدادات النظام', '/crm-settings')]),
      ];

  @override
  Widget build(BuildContext context) {
    final s = Session.I;
    final me = s.me;

    return CiPage(
      title: 'المزيد',
      eyebrow: 'modules',
      back: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const SizedBox(height: 8),

          // Profile Header
          _ProfileHeader(me: me),

          const SizedBox(height: 24),

          // Modules Sections
          for (final g in groups)
            if (g.$2.any((m) => s.can(m.$1))) ...[
              _SectionHeader(title: g.$1),
              const SizedBox(height: 12),
              _ModulesGrid(modules: g.$2.where((m) => s.can(m.$1)).toList()),
              const SizedBox(height: 20),
            ],
        ],
      ),
    );
  }
}

// ============================================================================
// Profile Header
// ============================================================================

class _ProfileHeader extends StatelessWidget {
  final Obj? me;
  const _ProfileHeader({required this.me});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.ci.surface,
        borderRadius: BorderRadius.circular(BrandRadius.xl),
        border: Border.all(color: context.ci.line, width: 1),
        boxShadow: [
          BoxShadow(
            color: context.ci.ink.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.ci.brand,
                  context.ci.brand.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: BoxDecoration(
                color: context.ci.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  color: context.ci.brand.withOpacity(0.1),
                  child: Center(
                    child: Text(
                      _getInitials(me?.s('name') ?? ''),
                      style: context.tt.titleLarge?.copyWith(
                        color: context.ci.brand,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  me?.s('name') ?? 'المستخدم',
                  style: context.tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.ci.brandSoft.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    me?.s('role') ?? '',
                    style: context.tt.labelSmall?.copyWith(
                      color: context.ci.brand,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Settings icon
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.ci.sunken,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.settings_outlined,
                size: 20,
                color: context.ci.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '؟';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '؟';
    if (parts.length == 1) {
      return parts[0].substring(0, 1).toUpperCase();
    }
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}

// ============================================================================
// Section Header
// ============================================================================

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.ci.brand,
                  context.ci.brand.withOpacity(0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: context.tt.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.ci.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Modules Grid
// ============================================================================

class _ModulesGrid extends StatelessWidget {
  final List<(String, String, String, String)> modules;
  const _ModulesGrid({required this.modules});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        final module = modules[index];
        return _ModuleTile(
          icon: module.$2,
          label: module.$3,
          onTap: () => context.push(module.$4),
        );
      },
    );
  }
}

// ============================================================================
// Module Tile
// ============================================================================

class _ModuleTile extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _ModuleTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BrandRadius.lg),
        child: Container(
          decoration: BoxDecoration(
            color: context.ci.surface,
            borderRadius: BorderRadius.circular(BrandRadius.lg),
            border: Border.all(color: context.ci.line, width: 1),
            boxShadow: [
              BoxShadow(
                color: context.ci.ink.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      context.ci.brand.withOpacity(0.1),
                      context.ci.brand.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: CiIcon(icon, size: 24, color: context.ci.brand),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  label,
                  style: context.tt.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.ci.ink,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// General Settings Screen
// ============================================================================

class GeneralSettingsScreen extends StatelessWidget {
  const GeneralSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Session.I;
    
    return CiPage(
      title: 'الإعدادات',
      eyebrow: 'settings',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Theme Section
          _SettingsSection(
            title: 'المظهر',
            children: [
              _SettingsTile(
                icon: Icons.brightness_6_rounded,
                title: 'الوضع الغامق',
                trailing: Switch(
                  value: s.darkMode,
                  onChanged: (v) => s.setDarkMode(v),
                  activeColor: context.ci.brand,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Account Section
          _SettingsSection(
            title: 'الحساب',
            children: [
              _SettingsTile(
                icon: Icons.person_outline_rounded,
                title: 'الملف الشخصي',
                subtitle: s.me?.s('name') ?? '',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go('/me'),  // Use go() instead of push()
              ),
              _SettingsTile(
                icon: Icons.logout_rounded,
                title: 'تسجيل الخروج',
                iconColor: context.ci.danger,
                titleColor: context.ci.danger,
                onTap: () => _logout(context),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // App Info
          const Center(child: CiLogo(height: 20)),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'الإصدار 1.0.0',
              style: context.tt.bodySmall?.copyWith(
                color: context.ci.subtle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await confirm(
      context,
      'تسجيل الخروج؟',
      body: 'متأكد إنك عايز تسجل الخروج؟',
      yes: 'تسجيل الخروج',
      danger: true,
    );
    
    if (!confirmed || !context.mounted) return;
    
    await Session.I.signOut();
    if (context.mounted) {
      context.go('/sign-in');
    }
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  
  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            title,
            style: context.tt.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.ci.subtle,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.ci.surface,
            borderRadius: BorderRadius.circular(BrandRadius.lg),
            border: Border.all(color: context.ci.line, width: 1),
          ),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  Divider(height: 1, color: context.ci.line),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? titleColor;
  
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BrandRadius.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (iconColor ?? context.ci.brand).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: iconColor ?? context.ci.brand,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.tt.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: titleColor ?? context.ci.ink,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: context.tt.bodySmall?.copyWith(
                          color: context.ci.subtle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// Contacts Screen (Existing)
// ============================================================================

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الأسماء',
    eyebrow: 'crm.contacts',
    body: PagedList(
      path: 'contacts',
      item: (c, x) => ListTile(
        onTap: () => c.push('/contacts/${x.i('id')}'),
        leading: Avatar(x.s('name')),
        title: Text(x.s('name')),
        subtitle: x.has('organization')
            ? Text(x.o('organization').s('name'))
            : null,
      ),
    ),
  );
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'بطاقة اسم',
    eyebrow: 'contact #$id',
    body: Loader(
      load: () => Api.I.get('contacts/$id'),
      builder: (c, r, _) {
        final d = r.o('data');
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [Text(d.s('name'), style: c.tt.headlineMedium)],
        );
      },
    ),
  );
}

class ContactFormScreen extends StatelessWidget {
  const ContactFormScreen({super.key, this.id});
  final int? id;

  @override
  Widget build(BuildContext context) {
    return CiPage(
      title: id == null ? 'اسم جديد' : 'تعديل اسم',
      eyebrow: 'contact.form',
      body: Center(child: Text('Form Screen')),
    );
  }
}
