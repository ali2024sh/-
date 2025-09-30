// lib/features/transfer/transfer_screen.dart

// استيراد مكتبة flutter/material.dart التي تحتوي على الويدجتس الأساسية من Material Design.
import 'package:flutter/material.dart';
// استيراد مكتبة google_fonts لتسهيل استخدام خطوط جوجل في التطبيق.
import 'package:google_fonts/google_fonts.dart';
// استيراد مكتبة provider للوصول إلى الـ Providers مثل UserProvider.
import 'package:provider/provider.dart';

// استيراد UserProvider الذي يحتوي على منطق العمليات المالية وحالة المستخدم.
import '../../core/providers/user_provider.dart';
// استيراد مساعد قاعدة البيانات، سنحتاجه هنا فقط للتحقق من وجود المستلم قبل بدء العملية.
import '../../core/database/database_helper.dart';

// تعريف الواجهة كـ StatefulWidget لأننا نحتاج لإدارة حالة داخلية.
class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

// كلاس الحالة (State) الخاص بـ TransferScreen.
class _TransferScreenState extends State<TransferScreen> {
  // إنشاء مفتاح عالمي (GlobalKey) للتحكم في الـ Form.
  final _formKey = GlobalKey<FormState>();

  // ✅ **تصحيح #1:** تم تغيير اسم المتحكم ليعكس وظيفته الجديدة.
  // إنشاء متحكم (Controller) لحقل إدخال رقم هاتف المستلم.
  final _recipientPhoneController = TextEditingController();

  // إنشاء متحكم (Controller) لحقل إدخال المبلغ.
  final _amountController = TextEditingController();

  // متغير منطقي (boolean) لتتبع حالة التحميل.
  bool _isLoading = false;

  // دالة غير متزامنة (async) لتنفيذ عملية التحويل.
  Future<void> _performTransfer() async {
    // التحقق من صحة جميع الحقول داخل الـ Form.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // الوصول إلى UserProvider.
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currentUser = userProvider.currentUser!;

    final amount = double.tryParse(_amountController.text);
    // ✅ **تصحيح #2:** تم قراءة القيمة من المتحكم الجديد.
    final recipientPhoneNumber = _recipientPhoneController.text;

    // --- بدء سلسلة التحقق من صحة العملية (Business Logic Validation) ---

    // 1. التحقق من أن المستخدم لا يحاول التحويل لنفسه.
    // `currentUser.username` الآن يحتوي على رقم هاتف المستخدم الحالي.
    if (recipientPhoneNumber == currentUser.username) {
      _showErrorDialog('لا يمكنك التحويل إلى نفسك.');
      return;
    }

    // 2. التحقق من أن المبلغ المدخل هو رقم صحيح وموجب.
    if (amount == null || amount <= 0) {
      _showErrorDialog('الرجاء إدخال مبلغ صحيح.');
      return;
    }

    // 3. التحقق من أن رصيد المستخدم الحالي كافٍ.
    if (currentUser.balance < amount) {
      _showErrorDialog('رصيدك غير كافٍ لإتمام هذه العملية.');
      return;
    }

    // 4. التحقق من أن المستخدم المستلم موجود فعلاً في قاعدة البيانات.
    final dbHelper = DatabaseHelper.instance;
    // ✅ **تصحيح #3:** تم استدعاء دالة البحث باستخدام رقم الهاتف.
    final recipientMap =
        await dbHelper.getUserByPhoneNumber(recipientPhoneNumber);
    if (recipientMap == null) {
      _showErrorDialog('رقم هاتف المستلم غير موجود.');
      return;
    }

    // --- بدء تنفيذ العملية الفعلية ---
    setState(() {
      _isLoading = true;
    });

    try {
      // استدعاء دالة `performTransfer` المركزية من `UserProvider`.
      // ✅ **تصحيح #4:** تم تمرير رقم هاتف المستلم إلى الدالة.
      await userProvider.performTransfer(
        recipientUsername: recipientPhoneNumber, // تمرير رقم الهاتف هنا.
        amount: amount,
        senderFullName: currentUser.fullName,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم التحويل بنجاح!'),
              backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorDialog('حدث خطأ غير متوقع أثناء التحويل.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // دالة مساعدة لعرض مربع حوار يحتوي على رسالة خطأ.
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
            onPressed: () => Navigator.of(ctx).pop(),
          )
        ],
      ),
    );
  }

  // دالة `build` هي المسؤولة عن بناء الواجهة الرسومية (UI) للشاشة.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تحويل الأموال',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ✅ **تصحيح #5:** تم تحديث حقل الإدخال بالكامل ليتناسب مع رقم الهاتف.
              TextFormField(
                // استخدام المتحكم الجديد.
                controller: _recipientPhoneController,
                // تغيير الملصق والأيقونة.
                decoration: const InputDecoration(
                    labelText: 'رقم هاتف المستلم',
                    prefixIcon: Icon(Icons.phone_android)),
                // عرض لوحة مفاتيح الأرقام.
                keyboardType: TextInputType.phone,
                // التحقق من أن الحقل ليس فارغًا.
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الرجاء إدخال رقم هاتف المستلم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                    labelText: 'المبلغ',
                    prefixIcon: Icon(Icons.money),
                    suffixText: 'ريال'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'هذا الحقل مطلوب' : null,
              ),

              const SizedBox(height: 32),

              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _performTransfer,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text('تأكيد التحويل',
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
