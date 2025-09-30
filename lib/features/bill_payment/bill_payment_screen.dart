// lib/features/bill_payment/bill_payment_screen.dart

// استيراد مكتبة flutter/material.dart.
import 'package:flutter/material.dart';
// استيراد مكتبة google_fonts.
import 'package:google_fonts/google_fonts.dart';
// استيراد مكتبة provider.
import 'package:provider/provider.dart';

// استيراد UserProvider.
import '../../core/providers/user_provider.dart';

// تعريف الواجهة كـ StatefulWidget لإدارة الحالة الداخلية.
class BillPaymentScreen extends StatefulWidget {
  const BillPaymentScreen({super.key});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

// كلاس الحالة (State) الخاص بـ BillPaymentScreen.
class _BillPaymentScreenState extends State<BillPaymentScreen> {
  // مفتاح عالمي للتحكم في الـ Form.
  final _formKey = GlobalKey<FormState>();
  // متحكم لحقل إدخال رقم الفاتورة.
  final _billNumberController = TextEditingController();
  // متحكم لحقل إدخال المبلغ.
  final _amountController = TextEditingController();
  // متغير لتخزين نوع الفاتورة المختار من القائمة المنسدلة، مع قيمة أولية.
  String _selectedBillType = 'كهرباء';
  // متغير منطقي لتتبع حالة التحميل.
  bool _isLoading = false;

  // دالة غير متزامنة لتنفيذ عملية دفع الفاتورة.
  Future<void> _performPayment() async {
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
        type: 'دفع فاتورة', // تمرير نوع العملية.
        // بناء وصف تفصيلي للعملية بناءً على اختيارات المستخدم.
        description:
            'دفع فاتورة $_selectedBillType رقم: ${_billNumberController.text}',
      );

      // إذا نجحت العملية.
      if (mounted) {
        // عرض رسالة نجاح.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تم دفع الفاتورة بنجاح!'),
              backgroundColor: Colors.green),
        );
        // إغلاق الشاشة.
        Navigator.of(context).pop();
      }
    } catch (e) {
      // في حال حدوث خطأ.
      _showErrorDialog('حدث خطأ غير متوقع أثناء عملية الدفع.');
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
        title: Text('دفع الفواتير',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // `DropdownButtonFormField` هو حقل اختيار من قائمة منسدلة يتكامل مع `Form`.
              DropdownButtonFormField<String>(
                value: _selectedBillType, // القيمة الحالية المختارة.
                decoration: const InputDecoration(
                    labelText: 'نوع الفاتورة', border: OutlineInputBorder()),
                // `items` هي قائمة الخيارات التي ستظهر للمستخدم.
                items: ['كهرباء', 'ماء', 'إنترنت', 'هاتف أرضي']
                    .map((label) =>
                        DropdownMenuItem(value: label, child: Text(label)))
                    .toList(), // تحويل الـ map إلى قائمة.
                // `onChanged` يتم استدعاؤها عند اختيار المستخدم لعنصر جديد.
                onChanged: (value) {
                  // تحديث حالة `_selectedBillType` بالقيمة الجديدة.
                  setState(() {
                    _selectedBillType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // حقل إدخال رقم الفاتورة.
              TextFormField(
                controller: _billNumberController,
                decoration: const InputDecoration(
                    labelText: 'رقم الفاتورة', prefixIcon: Icon(Icons.receipt)),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? 'الرجاء إدخال رقم الفاتورة' : null,
              ),
              const SizedBox(height: 16),

              // حقل إدخال المبلغ.
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                    labelText: 'المبلغ',
                    prefixIcon: Icon(Icons.money),
                    suffixText: 'ريال'),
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
                  onPressed: _performPayment,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text('تأكيد الدفع',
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
