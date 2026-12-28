/// Performance Configuration
/// Centralized performance settings and optimization flags
library;

class PerformanceConfig {
  // Performance Monitoring
  static const bool showFpsOverlay = false; // Set to true to show FPS counter
  static const bool enablePerformanceLogging = true; // Log performance metrics

  // Cache Configuration
  static const Duration defaultCacheTTL = Duration(minutes: 5);
  static const Duration shortCacheTTL = Duration(minutes: 1);
  static const Duration mediumCacheTTL = Duration(minutes: 10);
  static const Duration longCacheTTL = Duration(hours: 1);
  static const int maxMemoryCacheSize = 100;

  // Image Cache
  static const int imageCacheSize = 1000;
  static const int imageCacheSizeBytes = 100 * 1024 * 1024; // 100MB

  // List Optimization
  static const int defaultPageSize = 20;
  static const double lazyLoadThreshold = 0.8; // Load more at 80% scroll
  static const int listItemCacheExtent = 500;

  // Animation Performance
  static const bool reduceAnimationsOnLowEnd = true;
  static const int minFPSForFullAnimations = 45;

  // Debounce/Throttle
  static const Duration searchDebounce = Duration(milliseconds: 300);
  static const Duration scrollThrottle = Duration(milliseconds: 100);
  static const Duration tapDebounce = Duration(milliseconds: 300);

  // Network
  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Memory Management
  static const bool autoCleanupCache = true;
  static const Duration cacheCleanupInterval = Duration(minutes: 5);
  static const bool enableMemoryPressureHandler = true;

  // Lazy Loading
  static const bool enableLazyLoading = true;
  static const Duration deferredLoadTimeout = Duration(seconds: 10);
  static const int chunkSize = 50; // For chunk processing

  // Build Optimization
  static const bool enableRepaintBoundaries = true;
  static const bool enableAutoKeepAlive = true;
  static const bool enableMemorization = true;

  // Debug
  static const bool enablePerformanceMonitoring = true;
  static const bool logSlowOperations = true;
  static const Duration slowOperationThreshold = Duration(milliseconds: 100);
  static const bool enableFPSMonitor = false; // Set to true for debugging

  // Feature Flags
  static const bool enableOfflineMode = true;
  static const bool enableBackgroundSync = false;
  static const bool enablePushNotifications = true;
  static const bool enableBiometrics = false;
}

/// Performance Optimization Strategies by Screen
class ScreenOptimization {
  // Home Screen
  static const bool homeUseCachedData = true;
  static const Duration homeCacheTTL = Duration(minutes: 2);
  static const int homeMaxRecentItems = 10;

  // Tasks Screen
  static const bool tasksUseLazyLoading = true;
  static const int tasksPageSize = 20;
  static const bool tasksEnableFilter = true;

  // Chat Screen
  static const bool chatUseIncrementalLoading = true;
  static const int chatMessagesPerPage = 50;
  static const bool chatEnableRealtime = true;
  static const Duration chatPollingInterval = Duration(seconds: 15);

  // HR Screen
  static const bool hrCacheEmployeeData = true;
  static const Duration hrCacheTTL = Duration(hours: 1);
  static const bool hrEnableCalendarCache = true;

  // Sales Screen
  static const bool salesCacheLeadData = true;
  static const Duration salesCacheTTL = Duration(minutes: 5);
  static const bool salesEnablePipelineAnimation = true;

  // Mail Screen
  static const bool mailUseLazyLoading = true;
  static const int mailPageSize = 25;
  static const bool mailCacheMessages = true;

  // Projects Screen
  static const bool projectsUseLazyLoading = true;
  static const int projectsPageSize = 15;
  static const bool projectsCacheDetails = true;

  // Tickets Screen
  static const bool ticketsUseLazyLoading = true;
  static const int ticketsPageSize = 20;
  static const bool ticketsCacheDetails = true;
}

/// Device Performance Tier
enum PerformanceTier { high, medium, low }

class DevicePerformance {
  static PerformanceTier? _cachedTier;

  static PerformanceTier get tier {
    if (_cachedTier != null) return _cachedTier!;

    // Simple heuristic based on device characteristics
    // In production, use a more sophisticated method
    _cachedTier = PerformanceTier.medium;
    return _cachedTier!;
  }

  static bool get isHighEnd => tier == PerformanceTier.high;
  static bool get isMediumEnd => tier == PerformanceTier.medium;
  static bool get isLowEnd => tier == PerformanceTier.low;

  static bool get shouldReduceAnimations =>
      PerformanceConfig.reduceAnimationsOnLowEnd && isLowEnd;

  static bool get shouldUseLazyLoading => !isHighEnd;

  static int get recommendedPageSize {
    switch (tier) {
      case PerformanceTier.high:
        return 30;
      case PerformanceTier.medium:
        return 20;
      case PerformanceTier.low:
        return 10;
    }
  }
}
