# Personal Security Notes App

تطبيق Flutter للملاحظات الشخصية الآمنة يعمل بشكل كامل Offline بدون أي اتصال بالإنترنت.

## المميزات

- تطبيق يعمل بشكل كامل Offline
- حماية PIN للوصول إلى التطبيق
- إدارة الملاحظات مع مستويات حساسية (منخفض، متوسط، عالي)
- إضافة صور للملاحظات من الكاميرا أو المعرض
- البحث في الملاحظات
- الوضع الليلي/النهاري
- صورة ملف شخصي للمستخدم
- واجهة مستخدم عربية

## التقنيات المستخدمة

- Flutter
- Provider (State Management)
- SQLite (Sqflite) - قاعدة بيانات محلية
- SharedPreferences - تخزين الإعدادات
- Image Picker - اختيار الصور

## البنية المعمارية

```
lib/
├── models/
│   └── secure_note.dart
├── database/
│   └── notes_db.dart
├── providers/
│   ├── auth_provider.dart
│   ├── notes_provider.dart
│   ├── theme_provider.dart
│   └── user_provider.dart
├── screens/
│   ├── splash.dart
│   ├── create_pin.dart
│   ├── login.dart
│   ├── home.dart
│   ├── add_note.dart
│   ├── note_details.dart
│   ├── search.dart
│   └── settings.dart
├── widgets/
│   ├── custom_button.dart
│   └── pin_input_field.dart
└── main.dart
```

## التثبيت والتشغيل

1. تثبيت التبعيات:
```bash
flutter pub get
```

2. تشغيل التطبيق:
```bash
flutter run
```

## المطور

م / عبدالعليم القانص

تحت إشراف الدكتورة سندس النظاري
