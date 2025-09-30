// lib/core/services/pdf_generator.dart

// استيراد مكتبة للتعامل مع البيانات الثنائية (مثل بيانات الخطوط).
import 'dart:typed_data';
// استيراد مكتبة خدمات فلاتر للوصول إلى ملفات المشروع (الأصول).
import 'package:flutter/services.dart' show rootBundle;
// استيراد مكتبة PDF الرئيسية لتحديد الألوان والتنسيقات.
import 'package:pdf/pdf.dart';
// استيراد مكتبة ويدجتس PDF (باسم pw) لبناء عناصر المستند.
import 'package:pdf/widgets.dart' as pw;
// استيراد مكتبة الطباعة لعرض شاشة معاينة وطباعة الـ PDF.
import 'package:printing/printing.dart';
// استيراد مكتبة intl لتنسيق التواريخ والأرقام بشكل احترافي.
import 'package:intl/intl.dart';
// استيراد نموذج بيانات العملية (Transaction).
import '../models/transaction_model.dart' as model;
// استيراد نموذج بيانات المستخدم (User).
import '../models/user_model.dart';

// تعريف كلاس يحتوي على دوال ثابتة (static) لإنشاء الـ PDF.
// الدوال الثابتة يمكن استدعاؤها مباشرة من الكلاس دون الحاجة لإنشاء كائن منه.
class PdfGenerator {
  // الدالة الرئيسية التي تستقبل العملية والمستخدم الحالي لإنشاء الإيصال.
  static Future<void> generateAndPrintInvoice({
    required model.Transaction
        transaction, // العملية التي سيتم إنشاء إيصال لها.
    required User currentUser, // المستخدم الحالي لطباعة اسمه في الإيصال.
  }) async {
    // إنشاء مستند PDF جديد فارغ.
    final pdf = pw.Document();
    // تحميل ملف الخط العربي من مجلد الأصول (assets) كبيانات ثنائية.
    final fontData = await rootBundle.load("assets/fonts/Cairo-Regular.ttf");
    // إنشاء كائن خط (Font) يمكن لمكتبة PDF استخدامه من البيانات التي تم تحميلها.
    final arabicFont = pw.Font.ttf(fontData);

    // استدعاء الدالة الذكية للحصول على العناوين المناسبة لنوع العملية.
    final titles = _getDocumentTitles(transaction.type);
    final String documentTitle =
        titles['mainTitle']!; // العنوان الرئيسي للإيصال (مثل: سند إرسال حوالة).
    final String customerLabel =
        titles['customerLabel']!; // عنوان حقل العميل (مثل: اسم المرسل:).
    final String beneficiaryLabel =
        titles['beneficiaryLabel']!; // عنوان حقل المستفيد (مثل: اسم المستلم:).
    final String beneficiaryValue = _getBeneficiaryValue(
        transaction); // القيمة الفعلية للمستفيد (مثل: اسم الشخص).

    // إضافة صفحة جديدة إلى مستند الـ PDF.
    pdf.addPage(
      pw.Page(
        // تحديد اتجاه النص في الصفحة بأكملها من اليمين لليسار.
        textDirection: pw.TextDirection.rtl,
        // تطبيق الخط العربي على الصفحة كلها (للنص العادي والخط العريض).
        theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFont),
        // تحديد حجم الصفحة (A4).
        pageFormat: PdfPageFormat.a4,
        // دالة بناء محتوى الصفحة.
        build: (pw.Context context) {
          // استخدام عمود (Column) لترتيب عناصر الإيصال بشكل عمودي.
          return pw.Column(
            crossAxisAlignment:
                pw.CrossAxisAlignment.stretch, // جعل العناصر تمتد بعرض الصفحة.
            children: [
              _buildHeader(), // بناء ترويسة الشركة (الشعار ومعلومات الاتصال).
              pw.SizedBox(height: 20), // مسافة فارغة.
              pw.Center(
                  child: pw.Text(documentTitle,
                      style: pw.TextStyle(
                          fontSize: 24, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(height: 30), // مسافة فارغة.
              // بناء قسم تفاصيل العملية.
              _buildTransactionDetails(
                transaction: transaction,
                customerLabel: customerLabel,
                customerName: currentUser.fullName,
                beneficiaryLabel: beneficiaryLabel,
                beneficiaryValue: beneficiaryValue,
              ),
              pw.SizedBox(height: 40), // مسافة فارغة.
              // بناء جدول المبلغ والإجمالي.
              pw.Column(children: [
                _buildAmountTable(transaction),
                _buildTotalRow(transaction)
              ]),
              pw.SizedBox(height: 50), // مسافة فارغة.
              pw.Center(
                  child: pw.Text('شكرًا لثقتكم بخدمات شركة شملان',
                      style: const pw.TextStyle(
                          fontSize: 16, color: PdfColors.grey))),
              pw.Spacer(), // عنصر مرن يدفع ما بعده إلى أسفل الصفحة.
              _buildFooter(), // بناء تذييل الصفحة.
            ],
          );
        },
      ),
    );

    // استخدام مكتبة printing لعرض شاشة معاينة وطباعة الـ PDF الذي تم إنشاؤه.
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // دالة ذكية تُرجع العناوين الصحيحة بناءً على نوع العملية.
  static Map<String, String> _getDocumentTitles(String type) {
    // استخدام جملة `switch` للتحقق من نوع العملية.
    switch (type) {
      case 'تحويل صادر':
        return {
          'mainTitle': 'سند إرسال حوالة',
          'customerLabel': 'اسم المرسل:',
          'beneficiaryLabel': 'اسم المستلم:'
        };
      case 'تحويل وارد':
        return {
          'mainTitle': 'سند استلام حوالة',
          'customerLabel': 'اسم المستلم:',
          'beneficiaryLabel': 'اسم المرسل:'
        };
      case 'شحن رصيد':
        return {
          'mainTitle': 'إيصال شحن رصيد',
          'customerLabel': 'العميل:',
          'beneficiaryLabel': 'رقم الهاتف:'
        };
      case 'دفع فاتورة':
        return {
          'mainTitle': 'إيصال سداد فاتورة',
          'customerLabel': 'العميل:',
          'beneficiaryLabel': 'تفاصيل الفاتورة:'
        };
      case 'دفع لتاجر':
        return {
          'mainTitle': 'إيصال دفع لتاجر',
          'customerLabel': 'العميل:',
          'beneficiaryLabel': 'التاجر رقم:'
        };
      // --- الإضافة الجديدة هنا ---
      case 'سحب نقدي':
        // تحديد العناوين الخاصة بعملية السحب النقدي.
        return {
          'mainTitle': 'إيصال سحب نقدي',
          'customerLabel': 'العميل:',
          'beneficiaryLabel': 'نقطة السحب:'
        };
      default: // الحالة الافتراضية إذا لم يتطابق نوع العملية مع أي حالة.
        return {
          'mainTitle': 'إيصال عملية',
          'customerLabel': 'العميل:',
          'beneficiaryLabel': 'التفاصيل:'
        };
    }
  }

  // دالة ذكية تستخرج تفاصيل المستفيد من نص وصف العملية.
  static String _getBeneficiaryValue(model.Transaction transaction) {
    try {
      // استخدام `try-catch` لتجنب الأخطاء إذا كان تنسيق الوصف غير متوقع.
      if (transaction.type.contains('تحويل'))
        return transaction.description.split(' ').last;
      if (transaction.type == 'شحن رصيد')
        return transaction.description.split(':').last.trim();
      if (transaction.type == 'دفع فاتورة')
        return transaction.description.split(' ').sublist(2).join(' ');
      if (transaction.type == 'دفع لتاجر')
        return transaction.description.split(':').last.trim();
      // --- الإضافة الجديدة هنا ---
      if (transaction.type == 'سحب نقدي') {
        // في حالة السحب النقدي، يمكننا إظهار وصف عام أو ثابت.
        return 'وكيل معتمد';
      }
    } catch (e) {
      return transaction
          .description; // في حالة حدوث خطأ، أرجع الوصف الكامل كما هو.
    }
    return transaction.description; // إذا لم تتطابق أي حالة، أرجع الوصف الكامل.
  }

  // دالة مساعدة لبناء قسم تفاصيل العملية.
  static pw.Widget _buildTransactionDetails({
    required model.Transaction transaction,
    required String customerLabel,
    required String customerName,
    required String beneficiaryLabel,
    required String beneficiaryValue,
  }) {
    // تنسيق التاريخ والوقت بشكل مقروء.
    final formattedDate = DateFormat('yyyy/MM/dd').format(transaction.date);
    final formattedTime = DateFormat('hh:mm a').format(transaction.date);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildDetailRow('رقم العملية:', transaction.id.toString()),
        _buildDetailRow('تاريخ العملية:', '$formattedDate - $formattedTime'),
        pw.Divider(height: 20), // خط فاصل.
        _buildDetailRow(customerLabel, customerName),
        _buildDetailRow(beneficiaryLabel, beneficiaryValue),
      ],
    );
  }

  // دالة مساعدة لبناء ترويسة الشركة.
  static pw.Widget _buildHeader() {
    return pw.Column(children: [
      _buildLogo(), // بناء الشعار واسم الشركة.
      pw.SizedBox(height: 10),
      pw.Divider(thickness: 2, color: PdfColors.blueGrey), // خط فاصل سميك.
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround, children: [
        pw.Text('هاتف: +967 7777555000'),
        pw.Text('الموقع: www.shamlan.com'),
        pw.Text('البريد: info@shamlan.com'),
      ]),
    ]);
  }

  // دالة مساعدة لبناء شعار الشركة.
  static pw.Widget _buildLogo() {
    return pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
      pw.Container(
        width: 60,
        height: 60,
        decoration: const pw.BoxDecoration(
            shape: pw.BoxShape.circle, color: PdfColors.blue800),
        child: pw.Center(
            child: pw.Text('ش',
                style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 36,
                    fontWeight: pw.FontWeight.bold))),
      ),
      pw.SizedBox(width: 15),
      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('شركة شملان',
            style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                fontSize: 28,
                color: PdfColors.blue800)),
        pw.Text('للخدمات المالية والمصرفية',
            style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
      ]),
    ]);
  }

  // دالة مساعدة لبناء صف تفصيلي (عنوان وقيمة).
  static pw.Widget _buildDetailRow(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(children: [
        pw.SizedBox(
            width: 120,
            child: pw.Text(title,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
        pw.Text(value),
      ]),
    );
  }

  // دالة مساعدة لبناء جدول المبلغ.
  static pw.Widget _buildAmountTable(model.Transaction transaction) {
    return pw.Table.fromTextArray(
      headers: ['البيان', 'المبلغ'],
      data: [
        ['المبلغ الأساسي', '${transaction.amount.toStringAsFixed(2)} ريال'],
        ['الرسوم', '0.00 ريال']
      ],
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
      cellStyle: const pw.TextStyle(fontSize: 13),
      border: pw.TableBorder.all(),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellAlignment: pw.Alignment.center,
      cellAlignments: {0: pw.Alignment.centerRight},
    );
  }

  // دالة مساعدة لبناء صف الإجمالي.
  static pw.Widget _buildTotalRow(model.Transaction transaction) {
    return pw.Container(
      decoration: pw.BoxDecoration(
          color: PdfColors.blue100, border: pw.TableBorder.all()),
      padding: const pw.EdgeInsets.all(8),
      child: pw
          .Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('الإجمالي',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
        pw.Text('${transaction.amount.toStringAsFixed(2)} ريال',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
      ]),
    );
  }

  // دالة مساعدة لبناء تذييل الصفحة.
  static pw.Widget _buildFooter() {
    return pw.Column(children: [
      pw.Divider(),
      pw.SizedBox(height: 5),
      pw.Text('هذا المستند تم إنشاؤه بواسطة نظام محفظتي الإلكتروني وهو معتمد'),
    ]);
  }
}
