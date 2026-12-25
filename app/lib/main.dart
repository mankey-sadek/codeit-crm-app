import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/api.dart';
import 'core/api_cache.dart';
import 'core/constants.dart';
import 'core/push.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'core/image_cache.dart';
import 'features/home.dart';
import 'router.dart';
import 'ui/desktop.dart';
import 'ui/kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize API Cache
  await ApiCache.I.init();
  
  // Configure Image Cache
  ImageCacheConfig.configure();
  
  Push.onOpen = (link) {
    if (!Session.I.signedIn) return;
    router.push(link.startsWith('/') ? link : (crmLinkRoute(link) ?? '/notifications'));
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
    if (c != null && n != null) toast(c, [n.title, n.body].whereType<String>().where((x) => x.isNotEmpty).join(' · '));
  };
  
  // Boot Session
  await Session.I.boot();
  
  // Prefetch critical data after session is ready
  if (Session.I.signedIn) {
    _prefetchCriticalData();
  }
  
  runApp(const CodeItApp());
}

/// Prefetch critical data in background for instant UI
Future<void> _prefetchCriticalData() async {
  // Don't await - run in background
  Future.microtask(() async {
    try {
      // Prefetch home data
      final home = await Api.I.get('home');
      await ApiCache.I.set(
        CacheKeys.home(),
        home.j,
        ttl: const Duration(minutes: 2),
      );

      // Prefetch chat conversations
      final chat = await Api.I.get('chat');
      await ApiCache.I.set(
        CacheKeys.chat(),
        chat.j,
        ttl: const Duration(seconds: 30),
      );
      
      // Prefetch leads board
      final leads = await Api.I.get('leads/board');
      await ApiCache.I.set(
        CacheKeys.leads(),
        leads.j,
        ttl: const Duration(minutes: 1),
      );
    } catch (e) {
      // Silent fail - cache will be populated on demand
      debugPrint('Prefetch failed: $e');
    }
  });
}

class CodeItApp extends StatelessWidget {
  const CodeItApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Session.I,
        builder: (context, _) {
          final dark = Session.I.themeMode == ThemeMode.dark ||
              (Session.I.themeMode == ThemeMode.system && MediaQuery.platformBrightnessOf(context) == Brightness.dark);
          SectionColors.dark = dark;
          
          // Set system UI only when theme changes
          SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: dark ? Ci.darkTokens.surface : Ci.lightTokens.surface,
            systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          ));
          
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
            builder: (context, child) {
              // Set text direction based on locale
              final locale = Localizations.maybeLocaleOf(context) ?? const Locale('ar');
              final textDirection = locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;
              
              return Directionality(
                textDirection: textDirection,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: MediaQuery.of(context).textScaler.clamp(maxScaleFactor: 1.3),
                  ),
                  child: RepaintBoundary(
                    child: DesktopFrame(child: child!),
                  ),
                ),
              );
            },
          );
        },
      );
}
