import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../ui/kit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool busy = false, hide = true;
  String? error;
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
        );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (email.text.trim().isEmpty || pass.text.isEmpty) {
      setState(() => error = 'اكتب الإيميل وكلمة السر.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await Session.I.login(email.text, pass.text);
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (e) {
      // anything that isn't the CRM's answer (phone storage, a plugin): say so instead of doing nothing
      if (mounted) setState(() => error = 'حصلت مشكلة على الموبايل: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ci = context.ci;
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;
    final isMediumScreen = size.width >= 360 && size.width < 600;

    return Scaffold(
      body: Stack(
        children: [
          // Premium animated background
          Positioned.fill(child: _PremiumBackground(ci: ci)),

          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 20 : (isMediumScreen ? 24 : 32),
                  vertical: 24,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Premium Logo Section
                          _PremiumLogoSection(
                            ci: ci,
                            isSmallScreen: isSmallScreen,
                          ),

                          SizedBox(height: isSmallScreen ? 32 : 44),

                          // User Type Selection (Client vs Team)
                          _UserTypeSelector(
                            ci: ci,
                            isSmallScreen: isSmallScreen,
                          ),

                          SizedBox(height: isSmallScreen ? 24 : 32),

                          // Premium Welcome Text
                          _PremiumWelcomeText(
                            ci: ci,
                            isSmallScreen: isSmallScreen,
                          ),

                          SizedBox(height: isSmallScreen ? 24 : 32),

                          // Premium Form Card
                          _PremiumFormCard(
                            ci: ci,
                            isSmallScreen: isSmallScreen,
                            email: email,
                            pass: pass,
                            hide: hide,
                            error: error,
                            busy: busy,
                            onToggleHide: () => setState(() => hide = !hide),
                            onSubmit: submit,
                          ),

                          SizedBox(height: isSmallScreen ? 32 : 40),

                          // Premium Footer
                          _PremiumFooter(ci: ci, isSmallScreen: isSmallScreen),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// Premium UI Components
// ============================================================================

class _PremiumBackground extends StatelessWidget {
  final Ci ci;
  const _PremiumBackground({required this.ci});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                ci.surface,
                ci.sunken.withOpacity(0.3),
                ci.surface,
              ],
            ),
          ),
        ),

        // Grid overlay
        CustomPaint(
          painter: _PremiumGrid(
            ci.line.withValues(alpha: ci.dark ? .35 : .5),
            ci.brandSoft,
          ),
          size: Size.infinite,
        ),

        // Gradient glow top
        Positioned(
          top: -100,
          left: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  ci.brand.withOpacity(0.15),
                  ci.brand.withOpacity(0.05),
                  Colors.transparent,
                ],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),

        // Gradient glow bottom
        Positioned(
          bottom: -150,
          right: -100,
          child: Container(
            width: 350,
            height: 350,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  ci.brand.withOpacity(0.1),
                  ci.brand.withOpacity(0.03),
                  Colors.transparent,
                ],
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _PremiumGrid extends CustomPainter {
  _PremiumGrid(this.line, this.glow);
  final Color line, glow;

  @override
  void paint(Canvas c, Size s) {
    // Top glow
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -1.2),
          radius: 1.3,
          colors: [glow, glow.withOpacity(0)],
        ).createShader(Offset.zero & s),
    );

    // Grid lines
    final p = Paint()
      ..color = line
      ..strokeWidth = 1;
    for (double y = 36; y < s.height; y += 36) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
    for (double x = 36; x < s.width; x += 36) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
  }

  @override
  bool shouldRepaint(_PremiumGrid o) => o.line != line;
}

class _PremiumLogoSection extends StatelessWidget {
  final Ci ci;
  final bool isSmallScreen;
  const _PremiumLogoSection({required this.ci, required this.isSmallScreen});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Premium logo container
        Container(
          width: isSmallScreen ? 48 : 56,
          height: isSmallScreen ? 48 : 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ci.surface, ci.sunken.withOpacity(0.5)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ci.line.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: ci.brand.withOpacity(0.15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: ci.sunken.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _ZeSpaceLogo(
            size: isSmallScreen ? 28 : 32,
            starColor: ci.brand,
            isDark: ci.dark,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ZE SPACE',
                style: TextStyle(
                  fontFamily: kDisplay,
                  fontSize: isSmallScreen ? 17 : 19,
                  fontWeight: FontWeight.w700,
                  color: ci.ink,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'crm.zespace.com',
                style: mono(
                  context,
                  size: isSmallScreen ? 10.5 : 11.5,
                  color: ci.muted,
                  w: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Legacy terminal card widget - no longer used after UI redesign
/// Kept for reference or potential future use
@Deprecated('No longer used in current UI design')
class _PremiumTerminalCard extends StatelessWidget {
  final Ci ci;
  final bool isSmallScreen;
  const _PremiumTerminalCard({required this.ci, required this.isSmallScreen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 14 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ci.sunken.withOpacity(0.6),
            ci.sunken.withOpacity(0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ci.line.withOpacity(0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: ci.sunken.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Window controls
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 7),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          [
                            ci.danger.withOpacity(0.8),
                            ci.attn.withOpacity(0.8),
                            ci.success.withOpacity(0.8),
                          ][i],
                          [
                            ci.danger.withOpacity(0.5),
                            ci.attn.withOpacity(0.5),
                            ci.success.withOpacity(0.5),
                          ][i],
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2.5),
                      border: Border.all(
                        color: ci.line.withOpacity(0.3),
                        width: 0.5,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Command line
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '> ',
                    style: mono(
                      context,
                      size: isSmallScreen ? 12.5 : 13.5,
                      color: ci.brand,
                      w: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: 'login --team ze-space',
                    style: mono(
                      context,
                      size: isSmallScreen ? 12.5 : 13.5,
                      color: ci.muted,
                      w: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Cursor line
            Row(
              children: [
                Text(
                  '> ',
                  style: mono(
                    context,
                    size: isSmallScreen ? 12.5 : 13.5,
                    color: ci.brand,
                    w: FontWeight.w700,
                  ),
                ),
                const Caret(height: 15),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// User Type Selector (Client vs Team)
// ============================================================================

class _UserTypeSelector extends StatefulWidget {
  final Ci ci;
  final bool isSmallScreen;

  const _UserTypeSelector({required this.ci, required this.isSmallScreen});

  @override
  State<_UserTypeSelector> createState() => _UserTypeSelectorState();
}

class _UserTypeSelectorState extends State<_UserTypeSelector> {
  bool isClient = false; // false = Team member, true = Client

  @override
  Widget build(BuildContext context) {
    final ci = widget.ci;
    final isSmallScreen = widget.isSmallScreen;

    return Column(
      children: [
        // Toggle buttons
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ci.sunken.withOpacity(0.4),
                ci.sunken.withOpacity(0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ci.line.withOpacity(0.5), width: 1),
          ),
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              Expanded(
                child: _UserTypeButton(
                  ci: ci,
                  label: 'أنا من فريق ze space',
                  isSelected: !isClient,
                  onTap: () => setState(() => isClient = false),
                  isSmallScreen: isSmallScreen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _UserTypeButton(
                  ci: ci,
                  label: 'أنا عميل',
                  isSelected: isClient,
                  onTap: () => setState(() => isClient = true),
                  isSmallScreen: isSmallScreen,
                ),
              ),
            ],
          ),
        ),

        // Client info message
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: isClient
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Container(
                    padding: EdgeInsets.all(isSmallScreen ? 12 : 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ci.brandSoft.withOpacity(0.3),
                          ci.brandSoft.withOpacity(0.15),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: ci.brand.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                ci.brand.withOpacity(0.2),
                                ci.brand.withOpacity(0.1),
                              ],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: ci.brand,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'ستنتقل إلى بوابة الدعم: مشاريعك، وتذاكرك، وفواتيرك، وساعات الدعم.',
                            style: context.tt.bodySmall?.copyWith(
                              color: ci.ink,
                              height: 1.5,
                              fontSize: isSmallScreen ? 12 : 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _UserTypeButton extends StatelessWidget {
  final Ci ci;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSmallScreen;

  const _UserTypeButton({
    required this.ci,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          vertical: isSmallScreen ? 12 : 14,
          horizontal: isSmallScreen ? 12 : 16,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [ci.brand, ci.brand.withOpacity(0.85)],
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: ci.brand.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isSmallScreen ? 13 : 14,
            fontWeight: FontWeight.w700,
            color: isSelected ? ci.onBrand : ci.muted,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }
}

class _PremiumWelcomeText extends StatelessWidget {
  final Ci ci;
  final bool isSmallScreen;
  const _PremiumWelcomeText({required this.ci, required this.isSmallScreen});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'سجّل الدخول إلى حسابك',
          style: TextStyle(
            fontFamily: kDisplay,
            fontSize: isSmallScreen ? 24 : 30,
            fontWeight: FontWeight.w900,
            height: 1.3,
            letterSpacing: -0.8,
            color: ci.ink,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'بوابة دخول واحدة للجميع، ونوجّهك إلى المكان الصحيح.',
          style: context.tt.bodyMedium!.copyWith(
            color: ci.muted,
            height: 1.6,
            fontSize: isSmallScreen ? 14 : 15,
          ),
        ),
      ],
    );
  }
}

class _PremiumFormCard extends StatelessWidget {
  final Ci ci;
  final bool isSmallScreen;
  final TextEditingController email;
  final TextEditingController pass;
  final bool hide;
  final String? error;
  final bool busy;
  final VoidCallback onToggleHide;
  final VoidCallback onSubmit;

  const _PremiumFormCard({
    required this.ci,
    required this.isSmallScreen,
    required this.email,
    required this.pass,
    required this.hide,
    required this.error,
    required this.busy,
    required this.onToggleHide,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 20 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ci.surface, ci.sunken.withOpacity(0.3)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ci.line.withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: ci.brand.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: ci.sunken.withOpacity(0.5),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Email field
          _PremiumFieldLabel(
            ci: ci,
            label: 'الإيميل',
            icon: Icons.email_outlined,
            isSmallScreen: isSmallScreen,
          ),
          const SizedBox(height: 10),
          _PremiumTextField(
            ci: ci,
            controller: email,
            hintText: 'name@coditvision.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email, AutofillHints.username],
          ),

          const SizedBox(height: 20),

          // Password field
          _PremiumFieldLabel(
            ci: ci,
            label: 'كلمة السر',
            icon: Icons.lock_outlined,
            isSmallScreen: isSmallScreen,
          ),
          const SizedBox(height: 10),
          _PremiumTextField(
            ci: ci,
            controller: pass,
            hintText: '••••••••',
            obscureText: hide,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => onSubmit(),
            suffixIcon: IconButton(
              icon: Icon(
                hide
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: ci.subtle,
              ),
              onPressed: onToggleHide,
            ),
          ),

          // Error message
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: error == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            ci.dangerSoft.withOpacity(0.5),
                            ci.dangerSoft.withOpacity(0.3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ci.danger.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  ci.danger.withOpacity(0.2),
                                  ci.danger.withOpacity(0.1),
                                ],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: ci.danger,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              error!,
                              style: context.tt.bodyMedium!.copyWith(
                                color: ci.danger,
                                fontWeight: FontWeight.w600,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),

          SizedBox(height: isSmallScreen ? 24 : 28),

          // Premium submit button
          _PremiumSubmitButton(
            ci: ci,
            busy: busy,
            onPressed: onSubmit,
            isSmallScreen: isSmallScreen,
          ),
        ],
      ),
    );
  }
}

class _PremiumFieldLabel extends StatelessWidget {
  final Ci ci;
  final String label;
  final IconData icon;
  final bool isSmallScreen;

  const _PremiumFieldLabel({
    required this.ci,
    required this.label,
    required this.icon,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ci.brandSoft.withOpacity(0.5),
                ci.brandSoft.withOpacity(0.3),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: ci.brand.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Icon(icon, size: 16, color: ci.brand),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: context.tt.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: isSmallScreen ? 13 : 14,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _PremiumTextField extends StatelessWidget {
  final Ci ci;
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final List<String> autofillHints;
  final Function(String)? onSubmitted;
  final Widget? suffixIcon;

  const _PremiumTextField({
    required this.ci,
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    required this.keyboardType,
    required this.textInputAction,
    required this.autofillHints,
    this.onSubmitted,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ci.sunken.withOpacity(0.5),
            ci.sunken.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ci.line.withOpacity(0.5), width: 1),
        boxShadow: [
          BoxShadow(
            color: ci.sunken.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        autocorrect: false,
        enableSuggestions: false,
        smartDashesType: SmartDashesType.disabled,
        smartQuotesType: SmartQuotesType.disabled,
        textCapitalization: TextCapitalization.none,
        textDirection: TextDirection.ltr,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        onSubmitted: onSubmitted,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: ci.ink,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: ci.muted.withOpacity(0.6),
            fontWeight: FontWeight.w400,
          ),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

class _PremiumSubmitButton extends StatelessWidget {
  final Ci ci;
  final bool busy;
  final VoidCallback onPressed;
  final bool isSmallScreen;

  const _PremiumSubmitButton({
    required this.ci,
    required this.busy,
    required this.onPressed,
    required this.isSmallScreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: isSmallScreen ? 52 : 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: busy
              ? [ci.sunken, ci.sunken.withOpacity(0.7)]
              : [ci.brand, ci.brand.withOpacity(0.85)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: busy
            ? null
            : [
                BoxShadow(
                  color: ci.brand.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: ci.brand.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: busy ? null : onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            alignment: Alignment.center,
            child: busy
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: ci.onBrand,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'تسجيل الدخول',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 17,
                          fontWeight: FontWeight.w700,
                          color: ci.onBrand,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        Icons.arrow_back_rounded,
                        size: 20,
                        color: ci.onBrand,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _PremiumFooter extends StatelessWidget {
  final Ci ci;
  final bool isSmallScreen;

  const _PremiumFooter({required this.ci, required this.isSmallScreen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 14 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ci.sunken.withOpacity(0.3),
            ci.sunken.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ci.line.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  ci.muted.withOpacity(0.15),
                  ci.muted.withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.info_outline_rounded, size: 18, color: ci.muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'لست عميلًا بعد؟ تواصل معنا لنبدأ مشروعك',
              style: context.tt.bodySmall?.copyWith(
                color: ci.muted,
                height: 1.5,
                fontSize: isSmallScreen ? 12.5 : 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// ZE SPACE Logo Widget
// ============================================================================

class _ZeSpaceLogo extends StatelessWidget {
  final double size;
  final Color starColor;
  final bool isDark;

  const _ZeSpaceLogo({
    required this.size,
    required this.starColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ZeSpaceLogoPainter(
        starColor: starColor,
        isDark: isDark,
      ),
    );
  }
}

class _ZeSpaceLogoPainter extends CustomPainter {
  final Color starColor;
  final bool isDark;

  _ZeSpaceLogoPainter({required this.starColor, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    // Define colors - pure white triangles
    final triangleColor = Colors.white;
    final glowingLineColor = starColor; // Cyan vertical line

    // Triangle geometry - wide base, wide angle (~90 degrees)
    final top = size.height * 0.25;           // Start lower (wider angle)
    final bottom = size.height * 0.78;        // End higher (wider base)
    final leftBase = size.width * 0.05;       // Far left
    final rightBase = size.width * 0.95;      // Far right
    final gapWidth = size.width * 0.08;       // Gap for glowing line
    
    final leftInnerX = centerX - gapWidth / 2;
    final rightInnerX = centerX + gapWidth / 2;

    // LEFT TRIANGLE (Wide, pointing up)
    final leftPath = Path();
    leftPath.moveTo(leftInnerX, top);         // Top inner edge
    leftPath.lineTo(leftBase, bottom);        // Bottom left (far)
    leftPath.lineTo(leftInnerX, bottom);      // Bottom inner edge
    leftPath.close();

    final trianglePaint = Paint()
      ..color = triangleColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(leftPath, trianglePaint);

    // RIGHT TRIANGLE (Wide, pointing up)
    final rightPath = Path();
    rightPath.moveTo(rightInnerX, top);       // Top inner edge
    rightPath.lineTo(rightInnerX, bottom);    // Bottom inner edge
    rightPath.lineTo(rightBase, bottom);      // Bottom right (far)
    rightPath.close();

    canvas.drawPath(rightPath, trianglePaint);

    // ===== GLOWING VERTICAL LINE (Cyan) =====
    
    // Draw glowing line from top to star
    final starCenterY = bottom - size.height * 0.15; // 15% above bottom
    
    // Line glow layers
    for (var i = 0; i < 3; i++) {
      final glowWidth = (3.0 - i) * 1.5;
      final glowOpacity = (3.0 - i) * 0.15;
      
      final lineGlowPaint = Paint()
        ..color = glowingLineColor.withOpacity(glowOpacity)
        ..strokeWidth = glowWidth + 2
        ..style = PaintingStyle.stroke
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.0 + i * 2);

      canvas.drawLine(
        Offset(centerX, top),
        Offset(centerX, starCenterY),
        lineGlowPaint,
      );
    }

    // Main vertical line (solid)
    final linePaint = Paint()
      ..color = glowingLineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(centerX, top),
      Offset(centerX, starCenterY),
      linePaint,
    );

    // ===== STAR WITH POWERFUL GLOWING CIRCLE =====
    
    // Outer glow (widest, softest) - 5 layers for strong glow
    const glowLayers = [
      {'radius': 0.42, 'opacity': 0.08, 'blur': 32.0},
      {'radius': 0.36, 'opacity': 0.15, 'blur': 26.0},
      {'radius': 0.30, 'opacity': 0.25, 'blur': 20.0},
      {'radius': 0.24, 'opacity': 0.35, 'blur': 14.0},
      {'radius': 0.18, 'opacity': 0.50, 'blur': 8.0},
    ];

    for (final layer in glowLayers) {
      final glowPaint = Paint()
        ..color = starColor.withOpacity(layer['opacity'] as double)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, layer['blur'] as double);

      canvas.drawCircle(
        Offset(centerX, starCenterY),
        size.width * (layer['radius'] as double),
        glowPaint,
      );
    }

    // Core glowing circle (solid background)
    final corePaint = Paint()
      ..color = starColor.withOpacity(0.35)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(centerX, starCenterY),
      size.width * 0.15,
      corePaint,
    );

    // Draw 4-pointed star (compact)
    final starSize = size.width * 0.13;

    final starPaint = Paint()
      ..color = starColor
      ..style = PaintingStyle.fill;

    final starPath = _create4PointStar(centerX, starCenterY, starSize);
    canvas.drawPath(starPath, starPaint);
  }

  Path _create4PointStar(double centerX, double centerY, double size) {
    final path = Path();
    final outerRadius = size;
    final innerRadius = size * 0.38;

    // Create 4-pointed star (diamond shape with pointed ends)
    final points = [
      // Top point
      Offset(centerX, centerY - outerRadius),
      // Top-right inner
      Offset(centerX + innerRadius * 0.4, centerY - innerRadius * 0.4),
      // Right point
      Offset(centerX + outerRadius, centerY),
      // Bottom-right inner
      Offset(centerX + innerRadius * 0.4, centerY + innerRadius * 0.4),
      // Bottom point
      Offset(centerX, centerY + outerRadius),
      // Bottom-left inner
      Offset(centerX - innerRadius * 0.4, centerY + innerRadius * 0.4),
      // Left point
      Offset(centerX - outerRadius, centerY),
      // Top-left inner
      Offset(centerX - innerRadius * 0.4, centerY - innerRadius * 0.4),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    path.close();

    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
