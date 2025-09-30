// lib/core/models/transaction_model.dart

// تعريف كلاس يمثل نموذج بيانات العملية المالية.
class Transaction {
  // الخصائص (Attributes) الخاصة بالعملية.
  final int? id; // معرّف العملية في قاعدة البيانات.
  final int userId; // معرّف المستخدم الذي قام بالعملية.
  final String type; // نوع العملية (تحويل صادر، شحن رصيد، ...).
  final double amount; // مبلغ العملية.
  final String description; // وصف تفصيلي للعملية.
  final DateTime date; // تاريخ ووقت حدوث العملية.

  // المُنشئ (Constructor) الأساسي للكلاس.
  Transaction({
    this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
  });

  // دالة لتحويل كائن Transaction إلى صيغة Map لإرسالها إلى قاعدة البيانات.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'amount': amount,
      'description': description,
      // تخزين التاريخ كنص بصيغة ISO 8601 القياسية (سهلة القراءة والتحويل).
      'date': date.toIso8601String(),
    };
  }

  // مُنشئ إضافي لإنشاء كائن Transaction من صيغة Map قادمة من قاعدة البيانات.
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      userId: map['userId'],
      type: map['type'],
      amount: map['amount'],
      description: map['description'],
      // تحويل النص المخزن في قاعدة البيانات مرة أخرى إلى كائن DateTime.
      date: DateTime.parse(map['date']),
    );
  }
}
