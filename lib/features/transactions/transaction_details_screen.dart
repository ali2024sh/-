// lib/features/transactions/transaction_details_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// استيراد مكتبة intl لتنسيق التاريخ والوقت.
import 'package:intl/intl.dart';
// استيراد نماذج البيانات.
import '../../core/models/transaction_model.dart' as model;
import '../../core/models/user_model.dart';
// استيراد خدمة إنشاء الـ PDF.
import '../../core/services/pdf_generator.dart';

// واجهة غير تفاعلية (StatelessWidget) لأن كل البيانات التي تعرضها ثابتة وتأتي من الخارج.
class TransactionDetailsScreen extends StatelessWidget {
  final model.Transaction transaction;
  final User currentUser;

  const TransactionDetailsScreen({
    super.key,
    required this.transaction,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    // تحديد لون وإشارة المبلغ بناءً على نوع العملية.
    final isIncome =
        transaction.type == 'إيداع' || transaction.type == 'تحويل وارد';
    final color = isIncome ? Colors.green : Colors.red;
    final sign = isIncome ? '+' : '-';

    return Scaffold(
      appBar: AppBar(
        title: Text('تفاصيل العملية', style: GoogleFonts.cairo()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // بطاقة ملونة لعرض المبلغ بشكل بارز.
            Card(
              color: color,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text('المبلغ',
                        style: GoogleFonts.cairo(
                            fontSize: 18, color: Colors.white70)),
                    Text(
                      '$sign ${transaction.amount.toStringAsFixed(2)} ريال',
                      style: GoogleFonts.cairo(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // عرض باقي تفاصيل العملية باستخدام ويدجت مساعد.
            _buildDetailRow('الوصف:', transaction.description),
            _buildDetailRow('نوع العملية:', transaction.type),
            _buildDetailRow('رقم العملية:', transaction.id.toString()),
            _buildDetailRow(
                'التاريخ:', DateFormat('yyyy/MM/dd').format(transaction.date)),
            _buildDetailRow(
                'الوقت:', DateFormat('hh:mm a').format(transaction.date)),
            const Spacer(), // عنصر مرن لدفع الزر إلى أسفل الشاشة.
            // زر طباعة الإيصال.
            ElevatedButton.icon(
              icon: const Icon(Icons.print),
              label: const Text('طباعة الإيصال'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () async {
                // عند الضغط، استدعاء خدمة إنشاء الـ PDF مع تمرير بيانات العملية والمستخدم.
                await PdfGenerator.generateAndPrintInvoice(
                  transaction: transaction,
                  currentUser: currentUser,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت مساعد لعرض صف من التفاصيل (عنوان وقيمة).
  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: GoogleFonts.cairo(fontSize: 16, color: Colors.grey[600])),
          Text(value,
              style:
                  GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
