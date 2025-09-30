// استيراد مكتبة فلاتر الأساسية.
import 'package:flutter/material.dart';
// استيراد حزمة Firebase الأساسية.
import 'package:firebase_core/firebase_core.dart';
// استيراد حزمة Crashlytics لتتبع الأخطاء.
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
// استيراد حزمة Provider لإدارة الحالة.
import 'package:provider/provider.dart';

// استيراد الـ Providers التي أنشأناها.
import 'core/providers/theme_provider.dart';
import 'core/providers/user_provider.dart';

// استيراد شاشة المصادقة (تسجيل الدخول وإنشاء الحساب).
import 'features/auth/auth_screen.dart';
// استيراد الشاشة الرئيسية.
import 'features/home/home_screen.dart';

// الدالة الرئيسية `main`، وهي نقطة انطلاق أي تطبيق Dart أو Flutter.
void main() async {
  // التأكد من تهيئة كل مكونات فلاتر الأصلية قبل تشغيل أي كود آخر.
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة خدمات Firebase. `await` توقف التنفيذ حتى تكتمل هذه العملية.
  await Firebase.initializeApp();

  // إعداد معالج الأخطاء في فلاتر.
  // أي خطأ يحدث في إطار عمل فلاتر سيتم إرساله إلى Firebase Crashlytics.
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // تشغيل التطبيق عن طريق تمرير الويدجت الرئيسي (MyApp) إلى دالة runApp.
  runApp(const MyApp());
}

// الويدجت الرئيسي للتطبيق (StatelessWidget لأنه لا يتغير بعد بنائه).
class MyApp extends StatelessWidget {
  // المُنشئ الخاص بالويدجت.
  const MyApp({super.key});

  // دالة `build` هي المسؤولة عن بناء واجهة الويدجت.
  @override
  Widget build(BuildContext context) {
    // --- التغيير الجوهري هنا ---
    // استخدام `MultiProvider` لتوفير أكثر من Provider واحد للتطبيق بأكمله.
    return MultiProvider(
      // `providers` هي قائمة بكل الـ Providers التي نريد توفيرها.
      providers: [
        // 1. توفير `ChangeNotifierProvider` لـ `ThemeProvider`.
        // `create` تقوم بإنشاء نسخة جديدة من `ThemeProvider` عندما يتم بناء الويدجت.
        ChangeNotifierProvider(create: (ctx) => ThemeProvider()),
        // 2. توفير `ChangeNotifierProvider` لـ `UserProvider`.
        ChangeNotifierProvider(create: (ctx) => UserProvider()),
      ],
      // `Consumer` هو ويدجت يستمع للتغييرات في `ThemeProvider` لإعادة بناء `MaterialApp` عند تبديل الثيم.
      child: Consumer<ThemeProvider>(
        // `builder` يتم استدعاؤها في كل مرة يتغير فيها `themeProvider`.
        builder: (context, themeProvider, child) {
          // MaterialApp هو الويدجت الأساسي الذي يوفر ميزات مثل التنقل والثيمات.
          return MaterialApp(
            // عنوان التطبيق الذي يظهر في قائمة التطبيقات الحديثة في نظام التشغيل.
            title: 'محفظتي الإلكترونية',
            // إزالة شارة "Debug" التي تظهر في الزاوية العلوية اليمنى.
            debugShowCheckedModeBanner: false,
            // تطبيق الثيم (فاتح أو داكن) الذي يتم الحصول عليه من `themeProvider`.
            theme: themeProvider.themeData,
            // `home` تحدد الويدجت (الشاشة) التي ستظهر عند فتح التطبيق.
            // نستخدم `Consumer` آخر للاستماع إلى `UserProvider` لتحديد الشاشة التي يجب عرضها.
            home: Consumer<UserProvider>(
              builder: (context, userProvider, _) {
                // إذا كان هناك مستخدم مسجل دخوله (`currentUser` ليس null).
                if (userProvider.currentUser != null) {
                  // اذهب مباشرة إلى الشاشة الرئيسية.
                  return HomeScreen();
                } else {
                  // إذا لم يكن هناك مستخدم، اذهب إلى شاشة المصادقة.
                  return const AuthScreen();
                }
              },
            ),
          );
        },
      ),
    );
  }
}
