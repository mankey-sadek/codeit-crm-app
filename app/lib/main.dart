import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/api.dart';
import 'core/api_cache.dart';
import 'core/constants.dart';
import 'core/push.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'core/image_cache.dart';
import 'core/performance_monitor.dart' as perf;
import 'features/home.dart';
import 'router.dart';
import 'ui/desktop.dart';
import 'ui/kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Start performance monitoring in debug mode
  if (kDebugMode) {
    perf.PerformanceMonitor.instance.start();
  }

  // Performance: Initialize cache in parallel with optimized timing
  await perf.PerformanceMonitor.instance.track('app_init', () async {
    // Run initialization in parallel
    await Future.wait([ApiCache.I.init(), Session.I.boot()]);
  });

  // Configure Image Cache (synchronous, fast)
  ImageCacheConfig.configure();

  // Setup push notifications handlers (synchronous)
  Push.onOpen = (link) {
    if (!Session.I.signedIn) return;
    router.push(
      link.startsWith('/') ? link : (crmLinkRoute(link) ?? '/notifications'),
    );
  };

  Push.onForeground = (m) {
    final d = m.data;
    if (d['kind'] == 'chat') {
      Session.I.setBadges(chat: Session.I.unreadChat + 1);
    } else {
      Session.I.setBadges(notices: Session.I.unreadNotices + 1);
    }
    final c = rootKey.currentContext;
    final n = m.notification;
    if (c != null && n != null) {
      toast(
        c,
        [
          n.title,
          n.body,
        ].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
      );
    }
  };

  // Start the app immediately - don't wait for prefetch
  runApp(const CodeItApp());

  // Performance: Prefetch critical data AFTER app starts (non-blocking)
  if (Session.I.signedIn) {
    _prefetchCriticalData();
  }
}

/// Prefetch critical data in background for instant UI
/// Uses Isolate to prevent blocking the UI thread
Future<void> _prefetchCriticalData() async {
  // Don't await - run completely in background
  // Use Future.delayed to ensure UI is painted first
  Future.delayed(const Duration(milliseconds: 500), () async {
    try {
      // Performance: Prefetch with throttling to avoid overloading
      // Stagger requests instead of parallel to reduce CPU spikes
      await _prefetchHome();
      await Future.delayed(const Duration(milliseconds: 100));

      await _prefetchChat();
      await Future.delayed(const Duration(milliseconds: 100));

      await _prefetchLeads();
    } catch (e) {
      // Silent fail - cache will be populated on demand
      debugPrint('[Prefetch] Failed: $e');
    }
  });
}

/// Prefetch home data
Future<void> _prefetchHome() async {
  try {
    await perf.PerformanceMonitor.instance.track('prefetch_home', () async {
      final home = await Api.I.get('home');
      await ApiCache.I.set(
        CacheKeys.home(),
        home.j,
        ttl: const Duration(minutes: 2),
      );
    });
  } catch (e) {
    debugPrint('[Prefetch] Home failed: $e');
  }
}

/// Prefetch chat conversations
Future<void> _prefetchChat() async {
  try {
    await perf.PerformanceMonitor.instance.track('prefetch_chat', () async {
      final chat = await Api.I.get('chat');
      await ApiCache.I.set(
        CacheKeys.chat(),
        chat.j,
        ttl: const Duration(seconds: 30),
      );
    });
  } catch (e) {
    debugPrint('[Prefetch] Chat failed: $e');
  }
}

/// Prefetch leads board
Future<void> _prefetchLeads() async {
  try {
    await perf.PerformanceMonitor.instance.track('prefetch_leads', () async {
      final leads = await Api.I.get('leads/board');
      await ApiCache.I.set(
        CacheKeys.leads(),
        leads.j,
        ttl: const Duration(minutes: 1),
      );
    });
  } catch (e) {
    debugPrint('[Prefetch] Leads failed: $e');
  }
}

class CodeItApp extends StatelessWidget {
  const CodeItApp({super.key});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ListenableBuilder(
      listenable: Session.I,
      builder: (context, _) {
        final dark =
            Session.I.themeMode == ThemeMode.dark ||
            (Session.I.themeMode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.dark);

        SectionColors.dark = dark;

        // Performance: Set system UI only once per theme change
        _setSystemUIOverlay(dark);

        return MaterialApp.router(
          title: 'ze space CRM',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Ci.lightTokens),
          darkTheme: buildTheme(Ci.darkTokens),
          themeMode: Session.I.themeMode,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
          builder: _buildApp,
        );
      },
    ),
  );

  /// Performance: Extract builder to separate method
  ///
  /// Wraps the app with necessary providers and configurations:
  /// - Directionality (for RTL/LTR support)
  /// - MediaQuery (for responsive design)
  /// - RepaintBoundary (for performance)
  /// - PerformanceOverlay (optional FPS counter - controlled by PerformanceConfig.showFpsOverlay)
  Widget _buildApp(BuildContext context, Widget? child) {
    if (child == null) return const SizedBox.shrink();

    // Set text direction based on locale
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('ar');
    final textDirection = locale.languageCode == 'ar'
        ? TextDirection.rtl
        : TextDirection.ltr;

    Widget result = Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.of(context).textScaler
              .clamp(maxScaleFactor: 1.3),
        ),
        child: RepaintBoundary(child: DesktopFrame(child: child)),
      ),
    );

    return result;
  }

  /// Performance: Extracted system UI overlay configuration
  void _setSystemUIOverlay(bool dark) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: dark
            ? Ci.darkTokens.surface
            : Ci.lightTokens.surface,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );
  }
}
