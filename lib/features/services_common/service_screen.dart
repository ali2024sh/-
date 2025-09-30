// lib/features/services_common/service_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/database/database_helper.dart';
import '../../core/models/user_model.dart';
import '../../core/models/transaction_model.dart' as model;

// enum لتحديد نوع الخدمة التي سيتم عرضها في الشاشة.
enum ServiceType {
  topUp, // شحن رصيد
  payMerchant, // دفع لمتاجر
  cashOut, // سحب نقدي
}

// شاشة موحدة للخدمات التي تتطلب إدخال مبلغ فقط.
class ServiceScreen extends StatefulWidget {
  final User currentUser;
  final ServiceType serviceType;

  const ServiceScreen({
    super.key,
    required this.currentUser,
    required this.serviceType,
  });

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  // Controller للتحكم في حقل إدخال المبلغ.
  final _amountController = TextEditingController();
  // مفتاح للتحقق من صحة المدخلات في الفورم.
  final _formKey = GlobalKey<FormState>();
  // متغير لتتبع حالة التحميل عند الضغط على زر التأكيد.
  bool _isLoading = false;

  // دالة لتحديد عنوان الشاشة بناءً على نوع الخدمة.
  String _getTitle() {
    switch (widget.serviceType) {
      case ServiceType.topUp:
        return 'شحن رصيد';
      case ServiceType.payMerchant:
        return 'دفع لمتاجر';
      case ServiceType.cashOut:
        return 'سحب نقدي';
    }
  }

  // دالة لتحديد وصف العملية بناءً على نوع الخدمة.
  String _getDescription(String details) {
    switch (widget.serviceType) {
      case ServiceType.topUp:
        return 'شحن رصيد من الشبكة';
      case ServiceType.payMerchant:
        return 'دفع للتاجر رقم: $details';
      case ServiceType.cashOut:
        return 'سحب نقدي من الوكيل رقم: $details';
    }
  }

  // دالة لتنفيذ العملية عند الضغط على زر التأكيد.
  Future<void> _performTransaction() async {
    // التحقق من أن المدخلات صحيحة.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true; // بدء التحميل
    });

    final amount = double.tryParse(_amountController.text);
    final dbHelper = DatabaseHelper.instance;

    try {
      // التحقق من أن الرصيد كافٍ (باستثناء عملية شحن الرصيد).
      if (widget.serviceType != ServiceType.topUp &&
          widget.currentUser.balance < amount!) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('رصيدك غير كافٍ لإتمام هذه العملية.')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // تحديد الرصيد الجديد للمستخدم.
      final newBalance = widget.serviceType == ServiceType.topUp
          ? widget.currentUser.balance + amount!
          : widget.currentUser.balance - amount!;

      // --- الإصلاح الأول هنا ---
      // إنشاء كائن مستخدم محدث مع تمرير كل البيانات القديمة.
      final updatedUser = User(
        id: widget.currentUser.id,
        username: widget.currentUser.username,
        password: widget.currentUser.password,
        fullName: widget.currentUser.fullName, // تمرير الاسم الكامل القديم
        balance: newBalance,
      );

      // إنشاء كائن عملية جديد.
      final transaction = model.Transaction(
        userId: widget.currentUser.id!,
        type: _getTitle(), // استخدام عنوان الشاشة كنوع للعملية.
        description: _getDescription('555444'), // رقم وهمي للتاجر/الوكيل
        amount: amount,
        date: DateTime.now(),
      );

      // --- الإصلاح الثاني هنا ---
      // تنفيذ العمليات في قاعدة البيانات باستخدام toMap().
      await dbHelper.updateUser(updatedUser.toMap());
      await dbHelper.insertTransaction(transaction.toMap());

      // إظهار رسالة نجاح والعودة إلى الشاشة الرئيسية.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تمت العملية بنجاح!')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      // في حالة حدوث خطأ.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حدث خطأ غير متوقع أثناء تنفيذ العملية.')),
      );
    } finally {
      // إيقاف التحميل في جميع الحالات (نجاح أو فشل).
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(),
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // حقل إدخال المبلغ.
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
                // التحقق من أن الحقل ليس فارغًا وأن القيمة رقمية.
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال المبلغ';
                  }
                  if (double.tryParse(value) == null ||
                      double.parse(value) <= 0) {
                    return 'الرجاء إدخال مبلغ صحيح أكبر من الصفر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // زر تأكيد العملية.
              _isLoading
                  ? const CircularProgressIndicator() // إظهار مؤشر تحميل عند الضغط.
                  : ElevatedButton(
                      onPressed: _performTransaction,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text('تأكيد',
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
