# 🔍 Performance Profiling Guide

## Overview
Complete guide for profiling and optimizing ZE SPACE CRM performance.

---

## 🛠 Tools Available

### 1. Performance Monitor
Real-time tracking of operations, frame times, and metrics.

**Features:**
- ✅ Automatic frame time tracking
- ✅ Operation performance metrics
- ✅ FPS monitoring
- ✅ Frame drop detection
- ✅ Automatic reporting every 10s

**Usage:**
```dart
// Already enabled in main.dart for debug builds
// No additional setup needed!

// Manual operation tracking
await PerformanceMonitor.instance.track('my_operation', () async {
  // Your expensive operation
  return await heavyComputation();
});

// Synchronous tracking
final result = PerformanceMonitor.instance.trackSync('sync_op', () {
  return expensiveCalculation();
});

// Get current FPS
final fps = PerformanceMonitor.instance.currentFps;
print('Current FPS: $fps');

// Get metrics for specific operation
final metric = PerformanceMonitor.instance.getMetric('my_operation');
print('Average: ${metric.average}ms, Max: ${metric.max}ms');
```

**Output Example:**
```
📊 [Performance Report]
  Frames: avg 12.5ms (80.0 FPS)
  Worst: 18ms
  Operations:
    prefetch_home: 145.2ms avg, 230ms max (12 calls)
    filter_careers: 23.1ms avg, 45ms max (45 calls)
```

---

### 2. FPS Overlay
Visual real-time FPS display in debug mode.

**Enabled by default** in debug builds - shows green/red badge in top-right corner.

**Colors:**
- 🟢 Green: 50+ FPS (smooth)
- 🔴 Red: <50 FPS (performance issue)

**Disable:**
```dart
// In main.dart
return PerformanceOverlay(
  enabled: false, // Disable FPS overlay
  child: MaterialApp(...),
);
```

---

### 3. Memoization
Cache expensive function results with LRU eviction.

**Usage:**
```dart
import 'package:app/core/memoization.dart';

// Simple memoization (single argument)
final expensiveCalc = Memo.memoize1(
  (int n) {
    // Heavy computation
    return fibonacci(n);
  },
  maxSize: 100,
  ttl: Duration(minutes: 5),
);

// Use it
final result = expensiveCalc(42); // Computed
final cached = expensiveCalc(42); // From cache

// Multiple arguments
final compute = Memo.memoize2(
  (int a, int b) => a * b,
  maxSize: 50,
);

// Async operations
final fetchUser = Memo.memoizeAsync(
  (String userId) async {
    return await api.getUser(userId);
  },
  ttl: Duration(minutes: 10),
);
```

**Advanced:**
```dart
// Custom memoizer instance
final memoizer = Memoizer<Map<String, dynamic>, String>(
  maxSize: 200,
  ttl: Duration(hours: 1),
);

String processData(Map<String, dynamic> data) {
  return memoizer(data, (args) {
    // Expensive processing
    return jsonEncode(args);
  });
}

// Clear cache when needed
memoizer.clear();

// Get statistics
print(memoizer.stats);
// {size: 45, maxSize: 200, ttl: 3600, ...}
```

---

### 4. Isolate-Based Operations
Automatically offload heavy computations to background isolates.

**Already integrated** in DemoRepository - no code changes needed!

**How it works:**
```dart
// Small dataset (<100 items) - runs synchronously
final data = DemoRepository.instance.getData('GET', 'careers');

// Large dataset (>100 items) - automatically uses isolate
final bigData = await DemoRepository.instance.getDataAsync('GET', 'leads');
```

**Manual isolate usage:**
```dart
import 'package:flutter/foundation.dart';

// Heavy computation in isolate
final result = await compute(_heavyWork, inputData);

// Top-level or static function required
static String _heavyWork(Map<String, dynamic> data) {
  // CPU-intensive work here
  return processedData;
}
```

---

### 5. Timeline Events
Integration with Flutter DevTools Timeline.

**Usage:**
```dart
import 'package:app/core/performance_monitor.dart';

// Synchronous operation
final result = PerformanceEvent.track('my_operation', () {
  return expensiveCalc();
});

// Async operation
final data = await PerformanceEvent.trackAsync('fetch_data', () async {
  return await api.fetchData();
});

// Manual start/stop
PerformanceEvent.start('custom_operation');
try {
  // Your code
} finally {
  PerformanceEvent.finish();
}
```

**View in DevTools:**
1. Run app with `flutter run --profile`
2. Open Flutter DevTools
3. Go to **Timeline** tab
4. See your tracked events with timing

---

### 6. Rebuild Tracker
Monitor widget rebuild counts.

**Usage:**
```dart
class MyWidget extends StatelessWidget with RebuildTracker {
  @override
  Widget build(BuildContext context) {
    trackRebuild('MyWidget');
    
    return Container(...);
  }
}
```

**Output:**
```
🔄 [Rebuild] MyWidget rebuilt 10 times
🔄 [Rebuild] MyWidget rebuilt 20 times
```

**Warning signs:**
- Widget rebuilding >50 times = Performance issue
- Look for unnecessary setState() calls
- Check parent widget rebuilds

---

## 📊 Profiling Workflows

### Workflow 1: Identify Slow Operations

**Steps:**
1. Run app in debug mode
2. Watch console for performance warnings:
   ```
   ⚠️ [Performance] filter_careers took 125ms
   ⚠️ [Performance] Frame drop: 18ms (55.5 FPS)
   ```
3. Check 10-second reports for patterns
4. Focus on operations with high avg/max times

**Example:**
```
Operations:
  load_users: 234.5ms avg, 450ms max (5 calls)  ← Problem!
  filter_items: 12.3ms avg, 25ms max (120 calls) ← OK
```

**Solutions:**
- Use isolates for >100ms operations
- Add memoization for repeated calls
- Use caching for network requests

---

### Workflow 2: Fix Frame Drops

**Steps:**
1. Monitor FPS overlay
2. When FPS drops below 50:
   - Check console for frame drop warnings
   - Note which screen/action caused it
3. Use Flutter DevTools Timeline:
   ```bash
   flutter run --profile
   # Open DevTools → Timeline
   # Record while reproducing issue
   ```
4. Look for:
   - Long-running synchronous operations
   - Expensive build() methods
   - Large widget trees without RepaintBoundary

**Solutions:**
- Move heavy work to isolates
- Add RepaintBoundary to list items
- Use const constructors
- Lazy-load data

---

### Workflow 3: Optimize Specific Screen

**Example: Careers Screen**

```dart
// 1. Track screen load time
await PerformanceMonitor.instance.track('careers_screen_load', () async {
  final data = await loadCareersData();
  setState(() => this.data = data);
});

// 2. Memoize expensive operations
final _filterMemoizer = Memoizer<Map<String, dynamic>, List<Career>>();

List<Career> getFilteredCareers(Map<String, dynamic> query) {
  return _filterMemoizer(query, (q) {
    return careers.where((c) => matchesQuery(c, q)).toList();
  });
}

// 3. Add RepaintBoundary to list items
@override
Widget build(BuildContext context) {
  return ListView.builder(
    itemBuilder: (context, index) {
      return RepaintBoundary(
        child: CareerCard(careers[index]),
      );
    },
  );
}

// 4. Use const where possible
return const SizedBox(height: 10);
return const CircularProgressIndicator();
```

---

### Workflow 4: Release Build Verification

**Always test release builds for final performance!**

```bash
# 1. Build release APK
flutter build apk --release

# 2. Install and test
flutter install --release

# 3. Monitor with adb
adb logcat | grep -i choreographer

# Look for:
# ✅ No "Skipped N frames" messages
# ✅ Smooth scrolling
# ✅ Fast screen transitions
```

**Benchmarks:**
- Screen load: <500ms
- Filter change: <100ms
- List scroll: 60 FPS constant
- Animation: 60 FPS

---

## 🎯 Performance Checklist

### Before Each Release

- [ ] Run in --profile mode
- [ ] Check DevTools Timeline for >16ms frames
- [ ] Verify no console warnings about slow operations
- [ ] Test on low-end device (if available)
- [ ] Check memory usage (should be stable, no leaks)
- [ ] Verify app size (<50MB APK)
- [ ] Test offline mode performance
- [ ] Measure Time-to-Interactive (TTI) <2s

### Common Issues & Solutions

| Issue | Symptom | Solution |
|-------|---------|----------|
| Frame drops | FPS <50, jank | Add RepaintBoundary |
| Slow filters | >100ms latency | Use memoization + isolates |
| List scroll lag | Jank while scrolling | RepaintBoundary on items |
| Slow screen load | >1s to show content | Prefetch + cache data |
| Memory growth | App gets slower over time | Clear caches, fix leaks |
| Large APK | >100MB | Enable code shrinking |

---

## 🔧 Advanced Techniques

### 1. Custom Profiling Points

```dart
// Profile specific code sections
void processOrders() {
  PerformanceEvent.start('process_orders');
  
  for (final order in orders) {
    PerformanceEvent.start('validate_order');
    validate(order);
    PerformanceEvent.finish();
    
    PerformanceEvent.start('save_order');
    save(order);
    PerformanceEvent.finish();
  }
  
  PerformanceEvent.finish();
}
```

### 2. Memory Profiling

```dart
// Track memory usage
import 'dart:developer';

void checkMemory() {
  final vmStats = VMStatistics();
  print('Memory: ${vmStats.rss / 1024 / 1024}MB');
}
```

### 3. Network Profiling

```dart
// Track API call performance
final stopwatch = Stopwatch()..start();
final response = await api.get('users');
stopwatch.stop();

if (stopwatch.elapsedMilliseconds > 1000) {
  print('⚠️ Slow API call: ${stopwatch.elapsedMilliseconds}ms');
}
```

---

## 📚 Resources

**Flutter Performance Best Practices:**
- https://flutter.dev/docs/perf/best-practices
- https://flutter.dev/docs/perf/rendering-performance

**DevTools:**
- https://flutter.dev/docs/development/tools/devtools/performance

**Isolates:**
- https://dart.dev/guides/language/concurrency

**Profiling:**
- https://flutter.dev/docs/perf/rendering/shader

---

## 🎓 Summary

**Key Points:**
1. ✅ Performance monitoring is **automatic** in debug mode
2. ✅ FPS overlay shows **real-time** performance
3. ✅ Isolates **automatically** handle large datasets
4. ✅ Memoization **easy to add** for expensive operations
5. ✅ Timeline events integrate with **DevTools**

**When to Optimize:**
- Frame drops below 50 FPS
- Operations taking >100ms
- Widget rebuilding >50 times
- User reports "slow" or "laggy"

**Golden Rules:**
1. **Measure first**, optimize second
2. Use **const** everywhere possible
3. **RepaintBoundary** for list items
4. **Memoize** expensive computations
5. **Isolates** for CPU-heavy work
6. **Cache** network requests
7. Test in **--profile** mode

---

**Happy Profiling! 🚀**
