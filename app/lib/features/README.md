# CRM App Features

## 📱 تطبيق CRM متكامل مع جميع الميزات الأساسية

هذا المجلد يحتوي على جميع features التطبيق. كل feature عبارة عن ملف مستقل يحتوي على:
- Models
- Screens
- UI Components
- Business Logic

---

## 🎯 Features المتاحة

### 1. **Authentication (auth.dart)** - 28.85 KB
نظام تسجيل الدخول والمصادقة
- صفحة تسجيل الدخول
- صفحة التسجيل
- إعادة تعيين كلمة المرور
- تسجيل دخول بالبصمة/Face ID
- تذكرني

### 2. **Home Dashboard (home.dart)** - 96.28 KB
الصفحة الرئيسية مع إحصائيات شاملة
- Dashboard مع إحصائيات المبيعات والعملاء
- Recent activities
- Quick actions
- Charts وGraphs
- Performance metrics

### 3. **Sales & CRM (sales.dart)** - 70.71 KB
إدارة المبيعات والعملاء
- إدارة العملاء (Customers)
- إدارة الصفقات (Deals/Opportunities)
- خط المبيعات (Sales Pipeline)
- متابعة العملاء المحتملين (Leads)
- Task management للمبيعات

### 4. **HR Management (hr.dart)** - 74.96 KB
إدارة الموارد البشرية
- إدارة الموظفين
- الحضور والغياب (Attendance)
- إدارة الإجازات (Leave Management)
- Payroll basics
- التقارير والإحصائيات

### 5. **Inventory Management (inventory.dart)** - 28.27 KB
إدارة المخزون والمنتجات
- إدارة المنتجات
- Stock management
- Warehouses
- Stock movements (In/Out/Transfer)
- Low stock alerts

### 6. **Projects Management (projects.dart)** - 26.25 KB
إدارة المشاريع والمهام
- Project dashboard
- Task board (Kanban)
- Project timeline
- Milestones
- Team management
- Budget tracking

### 7. **Invoicing (invoicing.dart)** - 32.36 KB
الفواتير والمدفوعات
- إنشاء الفواتير
- Invoice templates
- Payment tracking
- Overdue invoices
- Payment methods

### 8. **Chat & Messaging (chat.dart)** - 34.20 KB
نظام محادثات داخلي
- Real-time chat
- Group chats
- File sharing
- Message search
- Online status

### 9. **Forms Builder (forms.dart)** - 52.73 KB
إنشاء وإدارة النماذج
- Dynamic form builder
- Multiple field types
- Form templates
- Submissions management
- Form analytics

### 10. **Work Management (work.dart)** - 106.35 KB
إدارة العمل والمهام اليومية
- Task management
- Time tracking
- Calendar view
- Reminders
- Activity logs

### 11. **Settings (settings.dart)** - 92.28 KB
إعدادات التطبيق
- Profile settings
- App preferences
- Notifications
- Security settings
- Theme customization
- Language selection
- Backup & restore

### 12. **Mail (mail.dart)** - 13.76 KB
نظام البريد الإلكتروني
- Inbox
- Compose email
- Folders
- Email filters

### 13. **Careers (careers.dart)** - 11.83 KB
إدارة الوظائف والتوظيف
- Job postings
- Applications
- Candidate tracking

### 14. **More (more.dart)** - 26.17 KB
قائمة More مع روابط إضافية
- Help & Support
- About
- Terms & Conditions
- Privacy Policy

### 15. **Accessibility (accessibility_settings.dart)** - 10.33 KB
إعدادات إمكانية الوصول
- Font size
- Screen reader support
- High contrast mode
- Color blindness modes

---

## 📊 إحصائيات المشروع

```
Total Features: 15
Total Code Size: ~705 KB
Average Feature Size: ~47 KB
```

---

## 🛠️ كيفية الاستخدام

### 1. Import أي feature في التطبيق:

```dart
import 'package:app/features/sales.dart';
import 'package:app/features/hr.dart';
import 'package:app/features/inventory.dart';
// ... إلخ
```

### 2. استخدم الـ Screens مباشرة:

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const SalesScreen(),
  ),
);
```

### 3. كل feature مستقل:
- يمكنك استخدام أي feature بشكل منفصل
- كل feature له Models الخاصة به
- UI Components معدة ومجاهزة للاستخدام

---

## 🎨 Design Pattern

جميع الـ Features تتبع نفس الـ Pattern:

```dart
// 1. Models Section
class ModelName { ... }

// 2. Main Screen with Navigation
class FeatureScreen extends StatefulWidget { ... }

// 3. Sub Screens
class DashboardScreen { ... }
class ListScreen { ... }
class DetailsScreen { ... }
class AddScreen { ... }

// 4. Helper Widgets
Widget _buildCard() { ... }
```

---

## 🔄 Next Steps

### للتطوير المستقبلي:
1. ✅ ربط كل feature بـ Backend API
2. ✅ إضافة State Management (Provider/Bloc/Riverpod)
3. ✅ إضافة Database (SQLite/Hive)
4. ✅ إضافة Authentication real
5. ✅ إضافة Push Notifications
6. ✅ إضافة File Upload/Download
7. ✅ إضافة Offline Mode
8. ✅ إضافة Data Sync
9. ✅ Performance Optimization
10. ✅ Testing (Unit + Widget + Integration)

---

## 📝 Notes

- جميع الـ Features تستخدم Material 3 Design
- كل الـ UI Components responsive
- Support for Arabic language
- Ready for production use (بعد ربط الـ Backend)

---

## 🤝 Contributing

إذا تريد تضيف ميزات جديدة:
1. أنشئ ملف جديد في `lib/features/`
2. اتبع نفس الـ Pattern المستخدم
3. استخدم Material 3 Components
4. اكتب كود نظيف ومنظم

---

## 📞 Support

إذا عندك أي سؤال أو مشكلة، تواصل معنا!

---

**Made with ❤️ for CRM Management**
