import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'obj.dart';
import 'push.dart';

/// Who is signed in, what they may open, and app preferences (theme).
class Session extends ChangeNotifier {
  Session._();
  static final Session I = Session._();

  Obj? me;
  bool booting = true;
  ThemeMode themeMode = ThemeMode.dark;
  int unreadNotices = 0;
  int unreadChat = 0;

  bool get signedIn => me != null;
  List<String> get screens => me?.ls('screens') ?? const [];
  bool can(String screen) => screens.contains(screen);
  bool get isAdmin => me?.b('is_admin') ?? false;
  String get firstName => (me?.s('name') ?? '').split(' ').first;

  Future<void> boot() async {
    final stopwatch = Stopwatch()..start();

    // ⚡ Fast path: load critical data only
    final p = await SharedPreferences.getInstance();

    // Load theme preference (fast)
    themeMode = switch (p.getString('theme')) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };

    // Check demo mode. The demo answers come from a local asset (fast), and the
    // first screen asks for data right away, so they must be loaded before it opens.
    if (p.getBool('demo') ?? false) Api.demo = true;
    await Api.loadDemo();

    // Load API token (fast - local storage only)
    await Api.I.load();

    // Set unauthorized handler
    Api.I.onUnauthorized = () {
      me = null;
      notifyListeners();
    };

    // ⚡ Load user profile from cache immediately (no network call)
    var fetchedNow = false;
    if (Api.I.hasToken) {
      final cachedProfile = _cached(p);
      if (cachedProfile != null) {
        me = Obj.of(cachedProfile);
      } else {
        // Signed in but no profile saved on this device (e.g. first run after an
        // update): ask the server once instead of sending the user to the login.
        try {
          me = (await Api.I.get('me')).o('user');
          _cache(p, me!);
          fetchedNow = true;
        } on ApiError catch (e) {
          if (kDebugMode)
            debugPrint('[Session] profile fetch failed: ${e.code}');
        }
      }
    }

    // ✅ Boot complete - UI can show now
    booting = false;
    notifyListeners();

    stopwatch.stop();
    if (kDebugMode) {
      debugPrint(
        '✅ [Session] Boot took ${stopwatch.elapsedMilliseconds}ms (cached)',
      );
    }

    // 🔄 Deferred tasks (non-blocking)
    _deferredBoot(p, refreshProfile: !fetchedNow);
  }

  /// Non-critical tasks that run after UI is ready
  Future<void> _deferredBoot(
    SharedPreferences p, {
    required bool refreshProfile,
  }) async {
    // Refresh profile from server in background
    if (refreshProfile && Api.I.hasToken && me != null) {
      unawaited(
        Future.microtask(() async {
          try {
            final fresh = (await Api.I.get('me')).o('user');
            if (fresh.j.isNotEmpty) {
              me = fresh;
              _cache(p, me!);
              notifyListeners();
              if (kDebugMode) {
                debugPrint('✅ [Session] Profile refreshed from server');
              }
            }
          } on ApiError catch (e) {
            // Offline or error - keep using cached profile
            if (kDebugMode) {
              debugPrint('⚠️ [Session] Profile refresh failed: ${e.code}');
            }
          }
        }),
      );
    }

    // Initialize push notifications in background
    unawaited(
      Future.microtask(() async {
        await Push.init();
        if (me != null) Push.register();
        if (kDebugMode) debugPrint('✅ [Session] Push notifications ready');
      }),
    );
  }

  /// What a phone keyboard may type that the web never does: Arabic-Indic digits (٠-٩, ۰-۹) and
  /// iOS "smart" quotes and dashes. Turned back into the plain characters the CRM stored.
  static String plainKeys(String v) {
    final b = StringBuffer();
    for (final r in v.runes) {
      if (r >= 0x660 && r <= 0x669) {
        b.writeCharCode(0x30 + r - 0x660);
      } else if (r >= 0x6F0 && r <= 0x6F9) {
        b.writeCharCode(0x30 + r - 0x6F0);
      } else {
        b.write(switch (r) {
          0x2018 || 0x2019 => "'",
          0x201C || 0x201D => '"',
          0x2013 || 0x2014 => '-',
          _ => String.fromCharCode(r),
        });
      }
    }
    return b.toString();
  }

  Future<void> login(String email, String password) async {
    email = plainKeys(email).trim().toLowerCase();
    password = plainKeys(password);
    final p = await SharedPreferences.getInstance();
    if (email.trim().toLowerCase() == kReviewEmail &&
        password == kReviewPassword) {
      // App Store / Google Play reviewers: the demo with made-up data, no CRM data is shown
      Api.demo = true;
      await p.setBool('demo', true);
      await Api.loadDemo();
    }
    final r = await Api.I.post('auth/login', {
      'email': email.trim(),
      'password': password,
      'device': defaultTargetPlatform.name,
    });
    await Api.I.saveToken(r.s('token'));
    me = r.o('user');
    _cache(await SharedPreferences.getInstance(), me!);
    notifyListeners();
    Push.register();
  }

  Future<void> signOut() async {
    await logout();
  }

  bool get darkMode => themeMode == ThemeMode.dark;

  Future<void> setDarkMode(bool dark) async {
    themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    final p = await SharedPreferences.getInstance();
    await p.setString('theme', dark ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> logout() async {
    await Push.unregister();
    try {
      await Api.I.post('auth/logout');
    } catch (_) {}

    // Clear all cached API data to prevent data leakage between users
    await Api.I.clearCache();

    await Api.I.saveToken(null);
    if (Api.demo && !kDemo) {
      Api.demo = false;
      (await SharedPreferences.getInstance()).remove('demo');
    }
    me = null;
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode m) async {
    themeMode = m;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('theme', m.name);
  }

  void setBadges({int? notices, int? chat}) {
    unreadNotices = notices ?? unreadNotices;
    unreadChat = chat ?? unreadChat;
    notifyListeners();
  }

  static Map<String, dynamic>? _cached(SharedPreferences p) {
    final s = p.getString('me');
    if (s == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(s));
    } catch (_) {
      return null;
    }
  }

  static void _cache(SharedPreferences p, Obj me) =>
      p.setString('me', jsonEncode(me.j));
}
