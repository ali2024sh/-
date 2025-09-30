// استيراد مكتبة فلاتر الأساسية.
import 'package:flutter/material.dart';
// استيراد مكتبة خطوط جوجل.
import 'package:google_fonts/google_fonts.dart';
// استيراد مكتبة Provider للوصول إلى UserProvider.
import 'package:provider/provider.dart';

// استيراد مساعد قاعدة البيانات (لإنشاء حساب جديد).
import '../../core/database/database_helper.dart';
// استيراد نموذج بيانات المستخدم (لإنشاء حساب جديد).
import '../../core/models/user_model.dart';
// استيراد UserProvider.
import '../../core/providers/user_provider.dart';

// واجهة تفاعلية (StatefulWidget) لأننا نحتاج لتغيير حالتها (التبديل بين تسجيل الدخول وإنشاء حساب).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // متغير منطقي (boolean) لتحديد ما إذا كنا في وضع تسجيل الدخول أم لا.
  bool _isLoginMode = true;

  // مفتاح عالمي للتحكم في نموذج الإدخال (Form).
  final _formKey = GlobalKey<FormState>();

  // ✅ **تصحيح #1:** تم تغيير اسم المتحكم ليعكس وظيفته الجديدة.
  // متحكمات (Controllers) لقراءة النصوص من حقول الإدخال.
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();

  // دالة للتبديل بين وضع تسجيل الدخول ووضع إنشاء الحساب.
  void _switchAuthMode() {
    // `setState` تُعلم فلاتر بأن الحالة قد تغيرت ويجب إعادة بناء الواجهة.
    setState(() {
      _isLoginMode = !_isLoginMode;
    });
  }

  // دالة غير متزامنة لمحاولة تسجيل الدخول أو إنشاء حساب.
  Future<void> _trySubmit() async {
    // التحقق من صحة الحقول في النموذج.
    final isValid = _formKey.currentState!.validate();
    // إغلاق لوحة المفاتيح.
    FocusScope.of(context).unfocus();

    // إذا كانت الحقول غير صالحة، لا تكمل.
    if (!isValid) {
      return;
    }

    // الوصول إلى UserProvider وحالة التحميل الخاصة به.
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    try {
      // إذا كنا في وضع تسجيل الدخول.
      if (_isLoginMode) {
        // ✅ **تصحيح #2:** تم استدعاء دالة `login` باستخدام نص متحكم الهاتف.
        // استدعاء دالة `login` من `UserProvider`.
        final success = await userProvider.login(
          _phoneController.text,
          _passwordController.text,
        );

        // إذا فشل تسجيل الدخول (الدالة أرجعت false).
        if (!success) {
          _showErrorDialog('رقم الجوال أو كلمة المرور غير صحيحة.');
        }
      } else {
        // إذا كنا في وضع إنشاء حساب جديد.
        final dbHelper = DatabaseHelper.instance;
        // ✅ **تصحيح #3:** البحث عن المستخدم الحالي باستخدام رقم الهاتف.
        // هذا السطر سيفشل مؤقتًا حتى نضيف دالة `getUserByPhoneNumber` في الخطوة التالية.
        final existingUser =
            await dbHelper.getUserByPhoneNumber(_phoneController.text);
        if (existingUser != null) {
          _showErrorDialog(
              'رقم الجوال هذا مسجل بالفعل. الرجاء استخدام رقم آخر.');
          return;
        }

        // ✅ **تصحيح #4:** تم تحديث إنشاء المستخدم الجديد ليستخدم رقم الهاتف كاسم مستخدم.
        // إنشاء كائن مستخدم جديد بالبيانات المدخلة ورصيد ابتدائي 5000.
        final newUser = User(
          // `username` في قاعدة البيانات سيحتوي الآن على رقم الهاتف.
          username: _phoneController.text,
          password: _passwordController.text,
          fullName: _fullNameController.text,
          balance: 5000.00,
        );

        // إدراج المستخدم الجديد في قاعدة البيانات.
        await dbHelper.insertUser(newUser.toMap());

        // عرض رسالة نجاح والتبديل إلى وضع تسجيل الدخول.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم إنشاء الحساب بنجاح! يمكنك الآن تسجيل الدخول.')),
        );
        _switchAuthMode();
      }
    } catch (error) {
      // في حال حدوث أي خطأ غير متوقع.
      _showErrorDialog('حدث خطأ غير متوقع. الرجاء المحاولة مرة أخرى.');
    }
  }

  // دالة لعرض مربع حوار يحتوي على رسالة خطأ.
  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('حسنًا'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<UserProvider>(context).isLoading;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 8.0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      _isLoginMode ? 'تسجيل الدخول' : 'إنشاء حساب جديد',
                      style: GoogleFonts.cairo(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    // ✅ **تصحيح #5:** تم تحديث حقل الإدخال بالكامل.
                    // حقل رقم الجوال.
                    TextFormField(
                      // استخدام المتحكم الجديد.
                      controller: _phoneController,
                      // تغيير الملصق والأيقونة.
                      decoration: const InputDecoration(
                        labelText: 'رقم الجوال',
                        prefixIcon: Icon(Icons.phone_android),
                      ),
                      // عرض لوحة مفاتيح الأرقام للمستخدم.
                      keyboardType: TextInputType.phone,
                      // التحقق من أن الحقل ليس فارغًا.
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'الرجاء إدخال رقم الجوال';
                        }
                        // يمكنك إضافة تحقق أكثر تعقيدًا هنا (مثل طول الرقم).
                        return null;
                      },
                    ),
                    // حقل الاسم الكامل (يظهر فقط في وضع إنشاء الحساب).
                    if (!_isLoginMode)
                      TextFormField(
                        controller: _fullNameController,
                        decoration: const InputDecoration(
                            labelText: 'الاسم الكامل',
                            prefixIcon: Icon(Icons.person_outline)),
                        validator: (value) =>
                            value!.isEmpty ? 'الرجاء إدخال الاسم الكامل' : null,
                      ),
                    // حقل كلمة المرور.
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: Icon(Icons.lock_outline)),
                      obscureText: true, // لإخفاء النص المدخل.
                      validator: (value) {
                        if (value!.isEmpty || value.length < 6) {
                          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    if (isLoading)
                      const CircularProgressIndicator()
                    else
                      Column(
                        children: [
                          ElevatedButton(
                            onPressed: _trySubmit,
                            child: Text(_isLoginMode ? 'دخول' : 'إنشاء حساب'),
                          ),
                          TextButton(
                            onPressed: _switchAuthMode,
                            child: Text(_isLoginMode
                                ? 'ليس لديك حساب؟ أنشئ واحدًا'
                                : 'لديك حساب بالفعل؟ سجل الدخول'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
