import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/session.dart';
import 'core/theme.dart';
import 'ui/page_transitions.dart';
import 'features/auth.dart';
import 'features/chat.dart';
import 'features/careers.dart';
import 'features/forms.dart';
import 'features/home.dart';
import 'features/hr.dart';
import 'features/mail.dart';
import 'features/more.dart';
import 'features/sales.dart';
import 'features/settings.dart';
import 'features/work.dart';
import 'ui/desktop.dart';
import 'ui/kit.dart';

// Navigator keys - defined once at top level to avoid duplicates
final rootKey = GlobalKey<NavigatorState>();
final _shellKeyHome = GlobalKey<NavigatorState>(debugLabel: 'shell-home');
final _shellKeyTasks = GlobalKey<NavigatorState>(debugLabel: 'shell-tasks');
final _shellKeyChat = GlobalKey<NavigatorState>(debugLabel: 'shell-chat');
final _shellKeyMe = GlobalKey<NavigatorState>(debugLabel: 'shell-me');
final _shellKeyMore = GlobalKey<NavigatorState>(debugLabel: 'shell-more');

GoRoute _r(
  String path,
  Widget Function(GoRouterState s) b, {
  TransitionType transition = TransitionType.fadeThrough,
}) => GoRoute(
  path: path,
  pageBuilder: (c, s) {
    // Generate unique key based on full location to avoid duplicates
    final location = s.uri.toString();
    return buildPageWithTransition(
      child: b(s), 
      type: transition,
      key: ValueKey(location), // Unique key per route location
    );
  },
);

int _id(GoRouterState s, [String k = 'id']) =>
    int.tryParse(s.pathParameters[k] ?? '') ?? 0;
int? _q(GoRouterState s, String k) =>
    int.tryParse(s.uri.queryParameters[k] ?? '');

final router = GoRouter(
  navigatorKey: rootKey,
  initialLocation: '/home',
  refreshListenable: Session.I,
  redirect: (c, s) {
    final inLogin = s.matchedLocation == '/login';
    if (Session.I.booting) return null;
    if (!Session.I.signedIn) return inLogin ? null : '/login';
    if (inLogin) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellKeyHome,
          routes: [
            GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeyTasks,
          routes: [
            GoRoute(path: '/tasks', builder: (c, s) => const TasksScreen()),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeyChat,
          routes: [
            GoRoute(path: '/chat', builder: (c, s) => const ChatListScreen()),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeyMe,
          routes: [
            GoRoute(path: '/me', builder: (c, s) => const MyFileScreen()),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellKeyMore,
          routes: [
            GoRoute(path: '/more', builder: (c, s) => const MoreScreen()),
          ],
        ),
      ],
    ),
    _r(
      '/search',
      (s) => const SearchScreen(),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/notifications',
      (s) => const NotificationsScreen(),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/settings',
      (s) => const GeneralSettingsScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/tasks/new',
      (s) => NewTaskScreen(
        projectId: int.tryParse(s.uri.queryParameters['project'] ?? ''),
      ),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/tasks/:id',
      (s) => TaskScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/tasks/:id/edit',
      (s) => NewTaskScreen(taskId: _id(s)),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/projects',
      (s) => const ProjectsScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/projects/new',
      (s) => ProjectFormScreen(organizationId: _q(s, 'organization')),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/projects/:id',
      (s) => ProjectScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/projects/:id/edit',
      (s) => ProjectFormScreen(id: _id(s)),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/tickets',
      (s) => const TicketsScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/tickets/new',
      (s) => NewTicketScreen(
        organizationId: _q(s, 'organization'),
        projectId: _q(s, 'project'),
      ),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/tickets/:id',
      (s) => TicketScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/support-packages',
      (s) => const PackagesScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/crm-settings',
      (s) => const CrmSettingsScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/crm-settings/:kind',
      (s) => settingsSection(s.pathParameters['kind'] ?? ''),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/invoices',
      (s) => const InvoicesScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/invoices/new',
      (s) => InvoiceFormScreen(
        organizationId: _q(s, 'organization'),
        projectId: _q(s, 'project'),
      ),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/invoices/:id',
      (s) => InvoiceScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/invoices/:id/edit',
      (s) => InvoiceFormScreen(id: _id(s)),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/leads',
      (s) => const LeadsBoardScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/leads/new',
      (s) => NewLeadScreen(personId: _q(s, 'person')),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/leads/:id',
      (s) => LeadScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/persons',
      (s) => const PersonsScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/persons/new',
      (s) => NewPersonScreen(organizationId: _q(s, 'organization')),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/persons/:id',
      (s) => PersonScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/organizations',
      (s) => const OrganizationsScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/organizations/new',
      (s) => const NewOrganizationScreen(),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/organizations/:id',
      (s) => OrganizationScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/activities',
      (s) => const ActivitiesScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/activities/new',
      (s) => NewActivityScreen(
        leadId: int.tryParse(s.uri.queryParameters['lead'] ?? ''),
        personId: int.tryParse(s.uri.queryParameters['person'] ?? ''),
      ),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/quotes',
      (s) => const QuotesScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/quotes/:id',
      (s) => QuoteScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/products',
      (s) => const ProductsScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/mail',
      (s) => const MailScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/mail/compose',
      (s) => ComposeScreen(
        to: s.uri.queryParameters['to'],
        subject: s.uri.queryParameters['subject'],
        parentId: int.tryParse(s.uri.queryParameters['parent'] ?? ''),
      ),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/mail/:folder/:id',
      (s) => MailViewScreen(
        folder: s.pathParameters['folder'] ?? 'inbox',
        id: _id(s),
      ),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/chat/new',
      (s) => const NewChatScreen(),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/chat/monitor',
      (s) => const ChatMonitorScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/chat/monitor/:id',
      (s) => MonitorConversationScreen(
        id: _id(s),
        title: s.uri.queryParameters['t'] ?? '',
      ),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/chat/:id',
      (s) => ConversationScreen(
        id: _id(s),
        title: s.uri.queryParameters['t'] ?? '',
      ),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/hr/leaves',
      (s) => const LeavesScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/hr/leaves/new',
      (s) => const NewLeaveScreen(),
      transition: TransitionType.slideUp,
    ),
    _r(
      '/hr/employees',
      (s) => const EmployeesScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/hr/employees/:id',
      (s) => EmployeeScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/hr/attendance',
      (s) => const AttendanceScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/hr/payroll',
      (s) => const PayrollScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/hr/payslips/:id',
      (s) => PayslipScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/careers',
      (s) => const CareersScreen(),
      transition: TransitionType.sharedAxis,
    ),
    _r(
      '/careers/:id',
      (s) => ApplicationScreen(id: _id(s)),
      transition: TransitionType.sharedAxis,
    ),
  ],
);

/// Bottom bar: الرئيسية · المهام · الشات · ملفي · المزيد (tabs the person can't open are hidden).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final s = Session.I;
    final tabs = <(int, String, String)>[
      (0, 'home', 'الرئيسية'),
      if (s.can('team_tasks')) (1, 'tasks', 'المهام'),
      if (s.can('chat')) (2, 'chat', 'الشات'),
      if (s.can('hr_me')) (3, 'staff', 'ملفي'),
      (4, 'dots', 'المزيد'),
    ];
    final current = tabs.indexWhere((t) => t.$1 == shell.currentIndex);

    return Scaffold(
      body: shell,
      bottomNavigationBar: isWide(context)
          ? null
          : _BottomBar(
              tabs: tabs,
              current: current < 0 ? 0 : current,
              shell: shell,
            ),
    );
  }
}

/// Extracted bottom bar to minimize rebuilds
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.tabs,
    required this.current,
    required this.shell,
  });

  final List<(int, String, String)> tabs;
  final int current;
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Session.I,
      builder: (context, _) {
        final s = Session.I;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                context.ci.surface.withValues(alpha: 0.95),
                context.ci.surface,
              ],
            ),
            border: Border(
              top: BorderSide(
                color: context.ci.line.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: context.ci.sunken.withValues(
                  alpha: context.ci.dark ? 0.5 : 0.3,
                ),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 68,
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: _PremiumTab(
                        icon: tabs[i].$2,
                        label: tabs[i].$3,
                        active: i == current,
                        badge: tabs[i].$1 == 2
                            ? s.unreadChat
                            : (tabs[i].$1 == 0 ? s.unreadNotices : 0),
                        semanticLabel: tabs[i].$3,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          shell.goBranch(
                            tabs[i].$1,
                            initialLocation: tabs[i].$1 == shell.currentIndex,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PremiumTab extends StatelessWidget {
  const _PremiumTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.badge = 0,
    this.semanticLabel,
  });

  final String icon, label;
  final bool active;
  final int badge;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = active ? context.ci.brand : context.ci.subtle;

    // Build semantic label
    String fullLabel = semanticLabel ?? label;
    if (active) {
      fullLabel += ' - محدد حالياً';
    }
    if (badge > 0) {
      fullLabel += ' - لديك $badge جديد';
    }

    // RepaintBoundary لتقليل repaints
    return RepaintBoundary(
      child: Semantics(
        label: fullLabel,
        button: true,
        selected: active,
        enabled: true,
        onTap: onTap,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Premium icon container with glow effect
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    tween: Tween(begin: 0, end: active ? 1 : 0),
                    builder: (context, value, child) => Transform.scale(
                      scale: 1.0 + (value * 0.08), // Reduced scale
                      child: Container(
                        width: 40, // Reduced from 48
                        height: 40, // Reduced from 48
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: active
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    context.ci.brandSoft.withValues(
                                      alpha: 0.6 * value,
                                    ),
                                    context.ci.brandSoft.withValues(
                                      alpha: 0.3 * value,
                                    ),
                                  ],
                                )
                              : null,
                          borderRadius: BorderRadius.circular(
                            12,
                          ), // Reduced from 14
                          border: active
                              ? Border.all(
                                  color: context.ci.brand.withValues(
                                    alpha: 0.2 * value,
                                  ),
                                  width: 1,
                                )
                              : null,
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: context.ci.brand.withValues(
                                      alpha: 0.2 * value,
                                    ),
                                    blurRadius: 12 * value,
                                    offset: Offset(0, 4 * value),
                                  ),
                                ]
                              : null,
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CiIcon(
                              icon,
                              size: 20,
                              color: color,
                            ), // Reduced from 24
                            if (badge > 0)
                              PositionedDirectional(
                                end: -6,
                                top: -6,
                                child: TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.elasticOut,
                                  tween: Tween(begin: 0, end: 1),
                                  builder: (context, value, child) =>
                                      Transform.scale(
                                        scale: value,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 2,
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 18,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: RadialGradient(
                                              colors: [
                                                context.ci.danger,
                                                context.ci.danger.withValues(
                                                  alpha: 0.8,
                                                ),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: context.ci.surface,
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: context.ci.danger
                                                    .withValues(alpha: 0.4),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            badge > 99 ? '99+' : '$badge',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: kDisplay,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                              height: 1.2,
                                              letterSpacing: -0.3,
                                            ),
                                          ),
                                        ),
                                      ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 2), // Reduced from 4
                  // Label with animation
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    tween: Tween(begin: 0, end: active ? 1 : 0),
                    builder: (context, value, child) => Text(
                      label,
                      style: TextStyle(
                        fontFamily: kFont,
                        fontSize: 10, // Reduced from 11
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: Color.lerp(
                          context.ci.subtle,
                          context.ci.brand,
                          value,
                        ),
                        letterSpacing: active ? -0.2 : 0,
                        height: 1.0, // Added to reduce line height
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
