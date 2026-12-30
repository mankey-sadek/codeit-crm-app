import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/brand_system.dart';

/// Premium Page Transitions Library
/// Provides smooth, branded transitions between screens

/// Fade Transition - ⚡ Optimized with RepaintBoundary
class FadePageTransition extends CustomTransitionPage {
  FadePageTransition({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: BrandAnimations.durationFast, // ⚡ Faster
         reverseTransitionDuration: BrandAnimations.durationFast,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return RepaintBoundary(
             child: FadeTransition(
               opacity: CurveTween(curve: BrandAnimations.curveSmooth)
                   .animate(animation),
               child: child,
             ),
           );
         },
       );
}

/// Slide Transition (from bottom) - ⚡ Optimized
class SlideUpPageTransition extends CustomTransitionPage {
  SlideUpPageTransition({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: BrandAnimations.durationFast, // ⚡ Faster
         reverseTransitionDuration: BrandAnimations.durationFast,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           const begin = Offset(0.0, 1.0);
           const end = Offset.zero;
           final tween = Tween(begin: begin, end: end);
           final curvedAnimation = CurvedAnimation(
             parent: animation,
             curve: BrandAnimations.curveSmooth,
           );

           return RepaintBoundary(
             child: SlideTransition(
               position: tween.animate(curvedAnimation),
               child: FadeTransition(opacity: curvedAnimation, child: child),
             ),
           );
         },
       );
}

/// Scale + Fade Transition
class ScalePageTransition extends CustomTransitionPage {
  ScalePageTransition({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: BrandAnimations.durationMedium,
         reverseTransitionDuration: BrandAnimations.durationMedium,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final curvedAnimation = CurvedAnimation(
             parent: animation,
             curve: BrandAnimations.curveSmooth,
           );

           return ScaleTransition(
             scale: Tween<double>(
               begin: 0.9,
               end: 1.0,
             ).animate(curvedAnimation),
             child: FadeTransition(opacity: curvedAnimation, child: child),
           );
         },
       );
}

/// Shared Axis Transition (Material Design) - ⚡ Optimized
class SharedAxisPageTransition extends CustomTransitionPage {
  SharedAxisPageTransition({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    this.direction = AxisDirection.left,
  }) : super(
         transitionDuration: BrandAnimations.durationFast, // ⚡ Faster
         reverseTransitionDuration: BrandAnimations.durationFast,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final curvedAnimation = CurvedAnimation(
             parent: animation,
             curve: BrandAnimations.curveSmooth,
           );

           final reverseCurvedAnimation = CurvedAnimation(
             parent: secondaryAnimation,
             curve: BrandAnimations.curveSmooth,
           );

           // Forward transition (entering page)
           final enterSlide = Tween<Offset>(
             begin: _getEnterOffset(direction),
             end: Offset.zero,
           ).animate(curvedAnimation);

           final enterFade = Tween<double>(
             begin: 0.0,
             end: 1.0,
           ).animate(curvedAnimation);

           // Reverse transition (exiting page)
           final exitSlide = Tween<Offset>(
             begin: Offset.zero,
             end: _getExitOffset(direction),
           ).animate(reverseCurvedAnimation);

           final exitFade = Tween<double>(
             begin: 1.0,
             end: 0.0,
           ).animate(reverseCurvedAnimation);

           return RepaintBoundary(
             child: SlideTransition(
               position: animation.status == AnimationStatus.reverse
                   ? exitSlide
                   : enterSlide,
               child: FadeTransition(
                 opacity: animation.status == AnimationStatus.reverse
                     ? exitFade
                     : enterFade,
                 child: child,
               ),
             ),
           );
         },
       );

  final AxisDirection direction;

  static Offset _getEnterOffset(AxisDirection direction) {
    switch (direction) {
      case AxisDirection.up:
        return const Offset(0.0, 0.3);
      case AxisDirection.down:
        return const Offset(0.0, -0.3);
      case AxisDirection.left:
        return const Offset(0.3, 0.0);
      case AxisDirection.right:
        return const Offset(-0.3, 0.0);
    }
  }

  static Offset _getExitOffset(AxisDirection direction) {
    switch (direction) {
      case AxisDirection.up:
        return const Offset(0.0, -0.3);
      case AxisDirection.down:
        return const Offset(0.0, 0.3);
      case AxisDirection.left:
        return const Offset(-0.3, 0.0);
      case AxisDirection.right:
        return const Offset(0.3, 0.0);
    }
  }
}

/// Fade Through Transition (Material Design) - ⚡ Optimized
class FadeThroughPageTransition extends CustomTransitionPage {
  FadeThroughPageTransition({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: BrandAnimations.durationFast, // ⚡ Faster
         reverseTransitionDuration: BrandAnimations.durationFast,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return RepaintBoundary(
             child: Stack(
               children: [
                 // Exiting page
                 FadeTransition(
                   opacity: Tween<double>(begin: 1.0, end: 0.0).animate(
                     CurvedAnimation(
                       parent: secondaryAnimation,
                       curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
                     ),
                   ),
                   child: ScaleTransition(
                     scale: Tween<double>(begin: 1.0, end: 0.92).animate(
                       CurvedAnimation(
                         parent: secondaryAnimation,
                         curve: const Interval(
                           0.0,
                           0.35,
                           curve: Curves.easeOut,
                         ),
                       ),
                     ),
                     child: Container(),
                   ),
                 ),
                 // Entering page
                 FadeTransition(
                   opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                     CurvedAnimation(
                       parent: animation,
                       curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
                     ),
                   ),
                   child: ScaleTransition(
                     scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                       CurvedAnimation(
                         parent: animation,
                         curve: const Interval(0.35, 1.0, curve: Curves.easeIn),
                       ),
                     ),
                     child: child,
                   ),
                 ),
               ],
             ),
           );
         },
       );
}

/// Custom Rotation + Fade Transition
class RotationPageTransition extends CustomTransitionPage {
  RotationPageTransition({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: BrandAnimations.durationSlow,
         reverseTransitionDuration: BrandAnimations.durationSlow,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final curvedAnimation = CurvedAnimation(
             parent: animation,
             curve: BrandAnimations.curveSmooth,
           );

           return RotationTransition(
             turns: Tween<double>(
               begin: 0.03,
               end: 0.0,
             ).animate(curvedAnimation),
             child: ScaleTransition(
               scale: Tween<double>(
                 begin: 0.9,
                 end: 1.0,
               ).animate(curvedAnimation),
               child: FadeTransition(opacity: curvedAnimation, child: child),
             ),
           );
         },
       );
}

/// No Transition (instant)
class NoTransitionPage extends CustomTransitionPage {
  NoTransitionPage({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  }) : super(
         transitionDuration: Duration.zero,
         reverseTransitionDuration: Duration.zero,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return child;
         },
       );
}

/// Helper function to create page with default transition
CustomTransitionPage buildPageWithTransition({
  required Widget child,
  required TransitionType type,
  LocalKey? key,
  String? name,
  Object? arguments,
  String? restorationId,
}) {
  switch (type) {
    case TransitionType.fade:
      return FadePageTransition(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      );
    case TransitionType.slideUp:
      return SlideUpPageTransition(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      );
    case TransitionType.scale:
      return ScalePageTransition(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      );
    case TransitionType.sharedAxis:
      return SharedAxisPageTransition(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      );
    case TransitionType.fadeThrough:
      return FadeThroughPageTransition(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      );
    case TransitionType.rotation:
      return RotationPageTransition(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      );
    case TransitionType.none:
      return NoTransitionPage(
        key: key,
        name: name,
        arguments: arguments,
        restorationId: restorationId,
        child: child,
      );
  }
}

enum TransitionType {
  fade,
  slideUp,
  scale,
  sharedAxis,
  fadeThrough,
  rotation,
  none,
}
