// lib/features/top_up/top_up_screen.dart

// استيراد مكتبة flutter/material.dart التي تحتوي على الويدجتس الأساسية.
import 'package:flutter/material.dart';
// استيراد مكتبة google_fonts لتسهيل استخدام خطوط جوجل.
import 'package:google_fonts/google_fonts.dart';
// استيراد مكتبة provider للوصول إلى الـ Providers.
import 'package:provider/provider.dart';

// استيراد UserProvider الذي يحتوي على منطق العمليات المالية.
import '../../core/providers/user_provider.dart';

// تعريف الواجهة كـ StatefulWidget لإدارة الحالة الداخلية (المتحكمات وحالة التحميل).
class TopUpScreen extends StatefulWidget {
  // المُنشئ الخاص بالواجهة. لا نحتاج لتمرير أي بيانات.
  const TopUpScreen({super.key});

  // إنشاء كائن الحالة (State) المرتبط بهذه الواجهة.
  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

// كلاس الحالة (State) الخاص بـ TopUpScreen.
class _TopUpScreenState extends State<TopUpScreen> {
  // مفتاح عالمي (GlobalKey) للتحكم في الـ Form.
  final _formKey = GlobalKey<FormState>();

  // متحكم (Controller) لحقل إدخال رقم الهاتف.
  final _phoneNumberController = TextEditingController();

  // متحكم (Controller) لحقل إدخال المبلغ.
  final _amountController = TextEditingController();

  // متغير منطقي (boolean) لتتبع حالة التحميل، قيمته الأولية `false`.
  bool _isLoading = false;

  // دالة غير متزامنة (async) لتنفيذ عملية شحن الرصيد.
  Future<void> _performTopUp() async {
    // التحقق من صحة الحقول باستخدام مفتاح الـ Form.
    if (!_formKey.currentState!.validate()) {
      return; // إيقاف التنفيذ إذا كانت الحقول غير صالحة.
    }

    // الوصول إلى UserProvider باستخدام `Provider.of` مع `listen: false`.
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    // الحصول على بيانات المستخدم الحالي من الـ Provider.
    final currentUser = userProvider.currentUser!;
    // محاولة تحويل نص المبلغ إلى رقم عشري.
    final amount = double.tryParse(_amountController.text);

    // --- بدء التحقق من صحة العملية ---

    // 1. التحقق من أن المبلغ المدخل هو رقم صحيح وموجب.
    if (amount == null || amount <= 0) {
      _showErrorDialog('الرجاء إدخال مبلغ صحيح.');
      return;
    }

    // 2. التحقق من أن رصيد المستخدم كافٍ.
    // ملاحظة: في تطبيق حقيقي، قد يتم الشحن من بطاقة خارجية. هنا نفترض الخصم من الرصيد.
    if (currentUser.balance < amount) {
      _showErrorDialog('رصيدك غير كافٍ لإتمام هذه العملية.');
      return;
    }

    // --- بدء تنفيذ العملية الفعلية ---

    // استدعاء `setState` لتغيير `_isLoading` إلى `true` وإظهار مؤشر التحميل.
    setState(() {
      _isLoading = true;
    });

    // استخدام `try-catch-finally` للتعامل مع الأخطاء.
    try {
      // استدعاء الدالة الموحدة `performSimpleTransaction` من `UserProvider`.
      // هذه هي الميزة الرئيسية للبنية الجديدة، حيث تم توحيد منطق العمليات البسيطة.
      await userProvider.performSimpleTransaction(
        amount: amount, // تمرير المبلغ.
        type: 'شحن رصيد', // تمرير نوع العملية لتسجيلها بشكل صحيح.
        description:
            'شحن رصيد لرقم: ${_phoneNumberController.text}', // تمرير وصف تفصيلي للعملية.
      );

      // التحقق من أن الواجهة لا تزال موجودة.
      if (mounted) {
        // عرض رسالة نجاح.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم شحن الرصيد بنجاح!'),
              backgroundColor: Colors.green),
        );
        // إغلاق الشاشة والعودة.
        Navigator.of(context).pop();
      }
    } catch (e) {
      // في حال حدوث أي خطأ، عرض رسالة.
      _showErrorDialog('حدث خطأ غير متوقع أثناء عملية الشحن.');
    } finally {
      // في جميع الحالات، إيقاف التحميل.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // دالة مساعدة لعرض مربع حوار يحتوي على رسالة خطأ.
  void _showErrorDialog(String message) {
    if (!mounted) return; // التحقق من وجود الواجهة.
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('حسنًا'),
            onPressed: () => Navigator.of(ctx).pop(),
          )
        ],
      ),
    );
  }

  // دالة `build` لبناء الواجهة الرسومية.
  @override
  Widget build(BuildContext context) {
    // `Scaffold` يوفر الهيكل الأساسي للشاشة.
    return Scaffold(
      // `AppBar` هو الشريط العلوي.
      appBar: AppBar(
        title: Text('شحن الرصيد',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      ),
      // `Padding` يضيف هوامش حول المحتوى.
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        // `Form` لتجميع والتحقق من حقول الإدخال.
        child: Form(
          key: _formKey, // ربط الـ Form بالمفتاح.
          // `Column` لترتيب العناصر عمودياً.
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch, // تمديد العناصر أفقياً.
            children: [
              // حقل إدخال رقم الهاتف.
              TextFormField(
                controller: _phoneNumberController, // ربط الحقل بالمتحكم.
                decoration: const InputDecoration(
                    labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone)),
                keyboardType:
                    TextInputType.phone, // تحديد لوحة المفاتيح للهواتف.
                validator: (value) =>
                    value!.isEmpty ? 'الرجاء إدخال رقم الهاتف' : null,
              ),
              const SizedBox(height: 16), // مسافة فارغة.

              // حقل إدخال المبلغ.
              TextFormField(
                controller: _amountController, // ربط الحقل بالمتحكم.
                decoration: const InputDecoration(
                    labelText: 'المبلغ',
                    prefixIcon: Icon(Icons.money),
                    suffixText: 'ريال'),
                keyboardType:
                    TextInputType.number, // تحديد لوحة المفاتيح للأرقام.
                validator: (value) =>
                    value!.isEmpty ? 'الرجاء إدخال المبلغ' : null,
              ),
              const SizedBox(height: 32), // مسافة فارغة.

              // عرض شرطي: إما مؤشر التحميل أو الزر.
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _performTopUp, // استدعاء دالة الشحن عند الضغط.
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text('تأكيد الشحن',
                      style: GoogleFonts.cairo(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
