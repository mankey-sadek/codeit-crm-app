# دليل استخدام FPS Counter (Performance Overlay)

## 📊 ما هو FPS Counter؟

**FPS Counter** = عداد يظهر سرعة التطبيق في الزاوية اليمنى العليا.

---

## 🎛️ كيفية التحكم فيه

### ✅ الطريقة الاحترافية (موصى بها)

**في ملف:** `lib/core/performance_config.dart`

```dart
class PerformanceConfig {
  // Performance Monitoring
  static const bool showFpsOverlay = false; // ← غير هنا!
  
  // false = مخفي (للإنتاج) ✅
  // true = ظاهر (للتطوير) 🔧
}
```

### 🔧 متى تستخدمه؟

#### **أثناء التطوير** (Development):
```dart
static const bool showFpsOverlay = true; // ✅ شغّله
```
- لمراقبة الأداء
- لاكتشاف المشاكل
- للتأكد من التحسينات

#### **في الإنتاج** (Production):
```dart
static const bool showFpsOverlay = false; // ✅ أطفيه
```
- المستخدم لا يحتاج رؤيته
- يعطي شكل احترافي
- يوفر موارد بسيطة

---

## 📱 الحالة الحالية

```dart
showFpsOverlay = false // ✅ مخفي
```

**النتيجة:** لن يظهر FPS Counter للمستخدمين 👍

---

## 🎯 معاني الألوان

عند التشغيل، الـ FPS Counter يظهر بألوان مختلفة:

| اللون | FPS | المعنى |
|------|-----|--------|
| 🟢 **أخضر** | 50-60 | ممتاز - أداء سلس |
| 🟡 **أصفر** | 30-49 | مقبول - فيه بطء بسيط |
| 🔴 **أحمر** | <30 | سيء - أداء بطيء |

---

## 🔍 طرق أخرى لمراقبة الأداء

### 1. Console Logs
```dart
static const bool enablePerformanceLogging = true;
```
- يطبع معلومات الأداء في الـ console
- لا يظهر على الشاشة
- أفضل للإنتاج

### 2. Flutter DevTools
```bash
flutter pub global activate devtools
flutter pub global run devtools
```
- أدوات احترافية للتحليل
- Timeline, Memory, Network
- لا تؤثر على التطبيق

### 3. Performance Reports
```dart
// في الكود
perf.PerformanceMonitor.instance.track('operation', () async {
  // your code
});
```
- يسجل أوقات العمليات
- يظهر في Console
- مفيد للتحسينات

---

## ⚙️ الإعدادات المتقدمة

في `lib/core/performance_config.dart`:

```dart
class PerformanceConfig {
  // Performance Monitoring
  static const bool showFpsOverlay = false;        // إظهار FPS Counter
  static const bool enablePerformanceLogging = true; // Logs في Console
  
  // Performance Thresholds
  static const bool logSlowOperations = true;       // تسجيل العمليات البطيئة
  static const Duration slowOperationThreshold = 
      Duration(milliseconds: 100);                  // حد البطء
  
  // FPS Monitor
  static const bool enableFPSMonitor = false;       // FPS monitoring
}
```

---

## 🎓 نصائح احترافية

### ✅ افعل:
- ✅ شغّل FPS Counter أثناء التطوير
- ✅ أطفيه قبل النشر للمستخدمين
- ✅ استخدم DevTools للتحليل المتقدم
- ✅ راقب الـ Logs للتأكد من الأداء

### ❌ لا تفعل:
- ❌ لا تنشر التطبيق والـ FPS Counter شغال
- ❌ لا تعتمد على FPS في Debug Mode فقط
- ❌ لا تهمل Performance Logs
- ❌ لا تنسى اختبار في Profile Mode

---

## 🚀 الخلاصة

| الإعداد | القيمة | متى |
|---------|-------|-----|
| **Development** | `true` | أثناء التطوير 🔧 |
| **Testing** | `true` | للاختبار والقياس 📊 |
| **Staging** | `false` | قبل النشر ⚠️ |
| **Production** | `false` | في الإنتاج ✅ |

---

## 📞 للتفعيل السريع

### أريد رؤية FPS Counter:
1. افتح: `lib/core/performance_config.dart`
2. غير: `showFpsOverlay = true`
3. Hot Reload (R)

### أريد إخفاءه:
1. افتح: `lib/core/performance_config.dart`
2. غير: `showFpsOverlay = false`
3. Hot Reload (R)

---

**الحالة الحالية:** ✅ **مخفي** (جاهز للإنتاج)

**التحكم من:** `lib/core/performance_config.dart`

**آخر تحديث:** ${DateTime.now().toString().split('.')[0]}
