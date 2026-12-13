# ✅ Testing Checklist - شاشة المهام

## 📋 خطوات الاختبار:

### 1. Hot Reload
```bash
# في الـ terminal اللي شغّال فيه flutter run
اضغط: r
# أو
Shift + F5 في VS Code
```

### 2. افتح شاشة المهام
- روح على التاب بتاع "المهام"
- لو مش ظاهر، روح من الـ navigation

### 3. شوف الـ Console Output
هتلاقي prints زي كده:
```
📊 Tasks data loaded:
  - Stats: open=5, late=2, review=3, done=10
  - Current col: doing
  - List count: 4
  - Manager: true
  - Columns keys: [todo, doing, review, done]
  - Queue: 2
```

### 4. Expected Results ✅

**لو كل حاجة شغّالة:**
- [ ] الـ KPI Cards ظاهرة بالأرقام الصح
- [ ] الـ Segments (todo, doing, review, done) شغّالة
- [ ] المهام ظاهرة في الـ list
- [ ] لو في queue، هتظهر تحت
- [ ] الـ animations شغّالة (SlideIn)
- [ ] التبديل بين الـ columns شغّال

**لو الداتا فاضية:**
- [ ] هيظهر "مفيش بيانات متاحة"
- [ ] فيه زرار "حدّث"

**لو في error:**
- [ ] هيظهر error message
- [ ] شوف الـ console للتفاصيل

---

## 🐛 مشاكل محتملة:

### المهام مش ظاهرة؟
1. شوف الـ console - إيه اللي مطبوع؟
2. لو `List count: 0` → يبقى الداتا فاضية من الـ API
3. لو في exception → شوف الـ stack trace

### الشاشة بيضا/فاضية؟
1. شوف لو في errors في الـ console
2. جرّب تعمل Hot Restart (Shift+R)
3. شوف لو الـ debug prints بتطلع

### Layout overflow؟
1. اعمل screenshot للـ error
2. شوف السطر رقم كام
3. أبلّغني عشان أصلحه

---

## 📸 Screenshots Needed:

لو حصلت أي مشكلة، ابعتلي:
1. Screenshot للشاشة
2. Console output (الـ prints)
3. أي errors لو ظهرت

---

## 🎯 Next Steps:

بعد ما تتأكد إن work.dart شغّال:
1. ✅ نصلح hr.dart (شاشة ملفي)
2. ✅ نحسّن الـ animations
3. ✅ نضيف features جديدة

---

**اختبر دلوقتي وأخبرني بالنتيجة!** 🚀
