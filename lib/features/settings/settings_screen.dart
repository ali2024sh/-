// lib/features/settings/settings_screen.dart

// استيراد مكتبة flutter/material.dart.
import 'package:flutter/material.dart';
// استيراد مكتبة google_fonts.
import 'package:google_fonts/google_fonts.dart';
// استيراد مكتبة provider للوصول إلى ThemeProvider.
import 'package:provider/provider.dart';

// استيراد ThemeProvider الذي يدير حالة الثيم (فاتح/داكن).
import '../../core/providers/theme_provider.dart';

// تعريف الواجهة كـ StatelessWidget لأنها لا تدير أي حالة داخلية بنفسها.
// حالتها (هل الوضع الداكن مفعل أم لا) تأتي من ThemeProvider.
class SettingsScreen extends StatelessWidget {
  // المُنشئ الخاص بالواجهة.
  const SettingsScreen({super.key});

  // دالة `build` لبناء الواجهة الرسومية.
  @override
  Widget build(BuildContext context) {
    // `Scaffold` يوفر الهيكل الأساسي للشاشة.
    return Scaffold(
      // `AppBar` هو الشريط العلوي.
      appBar: AppBar(
        title: Text('الإعدادات',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      ),
      // `body` هو المحتوى الرئيسي للشاشة.
      // `ListView` يجعل المحتوى قابلاً للتمرير، وهو مفيد لإضافة المزيد من الإعدادات مستقبلاً.
      body: ListView(
        // `padding` يضيف هوامش حول القائمة.
        padding: const EdgeInsets.all(16.0),
        // `children` هي قائمة الويدجتس داخل الـ ListView.
        children: [
          // `Consumer` هو ويدجت من مكتبة Provider يستمع إلى التغييرات في Provider معين.
          // هنا، هو يستمع إلى `ThemeProvider`.
          Consumer<ThemeProvider>(
            // `builder` هي دالة يتم استدعاؤها في كل مرة يتغير فيها `ThemeProvider`.
            // `context`: سياق البناء.
            // `themeProvider`: نسخة من ThemeProvider الذي نستمع إليه.
            // `child`: ويدجت ابن يمكن تمريره للـ builder لتحسين الأداء (لا نستخدمه هنا).
            builder: (context, themeProvider, child) {
              // `SwitchListTile` هو ويدجت جاهز يجمع بين نص، وصف، وزر تبديل (Switch).
              return SwitchListTile(
                // `title` هو النص الرئيسي للعنصر.
                title: Text('الوضع الداكن',
                    style: GoogleFonts.cairo(fontSize: 18)),
                // `subtitle` هو نص وصفي يظهر تحت العنوان.
                subtitle: Text('قم بتفعيل الوضع الداكن لراحة العين ليلاً',
                    style: GoogleFonts.cairo()),
                // `secondary` هو ويدجت يظهر في بداية الصف (على اليسار في LTR، على اليمين في RTL).
                // نعرض أيقونة تتغير بناءً على حالة الوضع الداكن.
                secondary: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                // `value` تحدد ما إذا كان زر التبديل في وضع التشغيل أم الإيقاف.
                // نربطها مباشرة بالحالة `isDarkMode` الموجودة في `ThemeProvider`.
                value: themeProvider.isDarkMode,
                // `onChanged` هي الدالة التي يتم استدعاؤها عند الضغط على زر التبديل.
                // `value` الجديدة (true/false) يتم تمريرها إلى هذه الدالة.
                onChanged: (bool value) {
                  // نستدعي دالة `toggleTheme` الموجودة في `ThemeProvider`.
                  // نستخدم `Provider.of` مع `listen: false` لأننا في دالة обратного вызова (callback)
                  // ولا نريد إعادة بناء هذا الجزء من الواجهة، فقط نريد تنفيذ فعل.
                  Provider.of<ThemeProvider>(context, listen: false)
                      .toggleTheme();
                },
              );
            },
          ),
          // `Divider` يضيف خطاً فاصلاً.
          const Divider(),
          // يمكنك إضافة المزيد من الإعدادات هنا في المستقبل، مثل:
          // ListTile(title: Text('تغيير كلمة المرور')),
          // ListTile(title: Text('اللغة')),
          // ListTile(title: Text('عن التطبيق')),
        ],
      ),
    );
  }
}
