// lib/core/providers/theme_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  // متغير داخلي لتخزين حالة الوضع الداكن.
  bool _isDarkMode = false;

  // `getter` عام للسماح للويدجتس الأخرى بمعرفة الحالة الحالية.
  bool get isDarkMode => _isDarkMode;

  // `getter` عام للحصول على بيانات الثيم الحالية (فاتح أو داكن).
  ThemeData get themeData => _isDarkMode ? _darkTheme : _lightTheme;

  // تعريف الثيم الفاتح.
  static final ThemeData _lightTheme = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.blue,
    visualDensity: VisualDensity.adaptivePlatformDensity,

    // ==================== التعديل الأول ====================
    // تحديد المظهر الافتراضي للأيقونات في الوضع الفاتح
    iconTheme: IconThemeData(
      color: Colors.black87, // لون داكن يظهر بوضوح على الخلفية الفاتحة
    ),
    // =======================================================
  );

  // تعريف الثيم الداكن.
  static final ThemeData _darkTheme = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.blue,
    visualDensity: VisualDensity.adaptivePlatformDensity,

    // ==================== التعديل الثاني (الأهم لمشكلتك) ====================
    // تحديد المظهر الافتراضي للأيقونات في الوضع الداكن
    iconTheme: IconThemeData(
      color: Colors.white, // لون أبيض يظهر بوضوح على الخلفية الداكنة
    ),
    // =======================================================================
  );

  // المُنشئ (Constructor) الخاص بالكلاس.
  ThemeProvider() {
    // عند إنشاء الكلاس، قم بتحميل التفضيلات المحفوظة.
    _loadFromPrefs();
  }

  // دالة لتبديل الثيم.
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    // حفظ الاختيار الجديد في الذاكرة الدائمة.
    _saveToPrefs();
    // إعلام جميع المستمعين (Consumers) بأن الحالة قد تغيرت ليقوموا بإعادة بناء أنفسهم.
    notifyListeners();
  }

  // دالة لتحميل حالة الوضع الداكن من SharedPreferences.
  _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    // اقرأ القيمة المحفوظة. إذا لم تكن موجودة، استخدم `false` كقيمة افتراضية.
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    notifyListeners();
  }

  // دالة لحفظ حالة الوضع الداكن في SharedPreferences.
  _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDarkMode', _isDarkMode);
  }
}
