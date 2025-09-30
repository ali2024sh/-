// lib/features/cash_withdrawal/cash_withdrawal_screen.dart

// استيراد مكتبة flutter/material.dart.
import 'package:flutter/material.dart';
// استيراد مكتبة google_fonts.
import 'package:google_fonts/google_fonts.dart';
// استيراد مكتبة provider.
import 'package:provider/provider.dart';

// استيراد UserProvider.
import '../../core/providers/user_provider.dart';

// تعريف الواجهة كـ StatefulWidget لإدارة الحالة الداخلية.
class CashWithdrawalScreen extends StatefulWidget {
  const CashWithdrawalScreen({super.key});

  @override
  State<CashWithdrawalScreen> createState() => _CashWithdrawalScreenState();
}

// كلاس الحالة (State) الخاص بـ CashWithdrawalScreen.
class _CashWithdrawalScreenState extends State<CashWithdrawalScreen> {
  // مفتاح عالمي للتحكم في الـ Form.
  final _formKey = GlobalKey<FormState>();
  // متحكم لحقل إدخال المبلغ.
  final _amountController = TextEditingController();
  // متغير منطقي لتتبع حالة التحميل.
  bool _isLoading = false;

  // دالة غير متزامنة لتنفيذ عملية السحب النقدي.
  Future<void> _performWithdrawal() async {
    // التحقق من صحة الحقول.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // الوصول إلى UserProvider والمستخدم الحالي.
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currentUser = userProvider.currentUser!;
    // تحويل نص المبلغ إلى رقم.
    final amount = double.tryParse(_amountController.text);

    // --- بدء التحقق من صحة العملية ---

    // 1. التحقق من أن المبلغ صحيح وموجب.
    if (amount == null || amount <= 0) {
      _showErrorDialog('الرجاء إدخال مبلغ صحيح.');
      return;
    }
    // 2. التحقق من كفاية الرصيد.
    if (currentUser.balance < amount) {
      _showErrorDialog('رصيدك غير كافٍ لإتمام هذه العملية.');
      return;
    }

    // --- بدء تنفيذ العملية الفعلية ---

    // تفعيل حالة التحميل.
    setState(() {
      _isLoading = true;
    });

    try {
      // استدعاء الدالة الموحدة `performSimpleTransaction` من `UserProvider`.
      await userProvider.performSimpleTransaction(
        amount: amount, // تمرير المبلغ.
        type: 'سحب نقدي', // تمرير نوع العملية.
        description: 'سحب نقدي من المحفظة', // تمرير وصف عام للعملية.
      );

      // إذا نجحت العملية.
      if (mounted) {
        // عرض رسالة نجاح.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم سحب المبلغ بنجاح!'),
              backgroundColor: Colors.green),
        );
        // إغلاق الشاشة.
        Navigator.of(context).pop();
      }
    } catch (e) {
      // في حال حدوث خطأ.
      _showErrorDialog('حدث خطأ غير متوقع.');
    } finally {
      // إيقاف التحميل في جميع الحالات.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // دالة مساعدة لعرض رسائل الخطأ.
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
              onPressed: () => Navigator.of(ctx).pop())
        ],
      ),
    );
  }

  // دالة `build` لبناء الواجهة.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('سحب نقدي',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // نص توضيحي للمستخدم.
              Text(
                'أدخل المبلغ الذي ترغب في سحبه من رصيدك',
                style: GoogleFonts.cairo(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // حقل إدخال المبلغ.
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: 'ريال',
                  prefixIcon: Icon(Icons.money_off),
                  border: OutlineInputBorder(), // إضافة إطار حول الحقل.
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'الرجاء إدخال المبلغ' : null,
              ),
              const SizedBox(height: 32),

              // عرض شرطي للزر أو مؤشر التحميل.
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ElevatedButton(
                  onPressed: _performWithdrawal,
                  // تنسيق الزر ليكون بحواف دائرية.
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('تأكيد السحب',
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
