import 'package:flutter/foundation.dart';

/// Analytics & Event Tracking
/// Track user interactions and app performance

class Analytics {
  static final Analytics _instance = Analytics._internal();
  factory Analytics() => _instance;
  Analytics._internal();

  static Analytics get I => _instance;

  bool _enabled = true;

  /// Initialize analytics
  Future<void> init() async {
    // TODO: Initialize analytics service (Firebase, Mixpanel, etc)
    if (kDebugMode) {
      debugPrint('[Analytics] Initialized');
    }
  }

  /// Enable/disable analytics
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Track screen view
  void trackScreen(String screenName) {
    if (!_enabled) return;
    _log('screen_view', {'screen_name': screenName});
  }

  /// Track event
  void trackEvent(String eventName, [Map<String, dynamic>? parameters]) {
    if (!_enabled) return;
    _log(eventName, parameters);
  }

  /// Track user action
  void trackAction(String action, {String? category, String? label}) {
    if (!_enabled) return;
    _log('user_action', {
      'action': action,
      if (category != null) 'category': category,
      if (label != null) 'label': label,
    });
  }

  /// Track error
  void trackError(Object error, StackTrace? stackTrace, {bool fatal = false}) {
    if (!_enabled) return;
    _log('error', {
      'error': error.toString(),
      'fatal': fatal,
      if (stackTrace != null) 'stack_trace': stackTrace.toString(),
    });
  }

  /// Track performance
  void trackPerformance(String metric, num value, {String? unit}) {
    if (!_enabled) return;
    _log('performance', {
      'metric': metric,
      'value': value,
      if (unit != null) 'unit': unit,
    });
  }

  /// Track API call
  void trackApiCall(String endpoint, {int? statusCode, int? duration}) {
    if (!_enabled) return;
    _log('api_call', {
      'endpoint': endpoint,
      if (statusCode != null) 'status_code': statusCode,
      if (duration != null) 'duration_ms': duration,
    });
  }

  /// Track user property
  void setUserProperty(String name, String value) {
    if (!_enabled) return;
    _log('set_user_property', {'name': name, 'value': value});
  }

  /// Track conversion
  void trackConversion(String conversionName, {double? value, String? currency}) {
    if (!_enabled) return;
    _log('conversion', {
      'name': conversionName,
      if (value != null) 'value': value,
      if (currency != null) 'currency': currency,
    });
  }

  void _log(String event, Map<String, dynamic>? params) {
    if (kDebugMode) {
      debugPrint('[Analytics] $event: $params');
    }
    // TODO: Send to analytics service
  }
}

/// Analytics Events Constants
class AnalyticsEvents {
  // Screen views
  static const screenHome = 'home';
  static const screenTasks = 'tasks';
  static const screenChat = 'chat';
  static const screenProfile = 'profile';
  static const screenSettings = 'settings';

  // User actions
  static const actionLogin = 'login';
  static const actionLogout = 'logout';
  static const actionCreateTask = 'create_task';
  static const actionCompleteTask = 'complete_task';
  static const actionSendMessage = 'send_message';
  static const actionSearch = 'search';

  // Features
  static const featureUsed = 'feature_used';
  static const errorOccurred = 'error_occurred';
}
