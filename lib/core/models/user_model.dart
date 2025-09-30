// lib/core/models/user_model.dart

// تعريف كلاس يمثل نموذج بيانات المستخدم.
class User {
  // الخصائص (Attributes) الخاصة بالمستخدم.
  final int?
      id; // معرّف المستخدم في قاعدة البيانات (يمكن أن يكون null للمستخدم الجديد).
  final String username; // اسم المستخدم (للدخول).
  final String password; // كلمة المرور.
  final String fullName; // الاسم الكامل للمستخدم.
  final double balance; // رصيد المستخدم.

  // المُنشئ (Constructor) الأساسي للكلاس.
  User({
    this.id,
    required this.username,
    required this.password,
    required this.fullName,
    required this.balance,
  });

  // دالة لتحويل كائن User إلى صيغة Map (مفتاح-قيمة).
  // هذه الدالة مفيدة عند إدراج أو تحديث البيانات في قاعدة البيانات.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'fullName': fullName,
      'balance': balance,
    };
  }

  // مُنشئ إضافي (Factory Constructor) لإنشاء كائن User من صيغة Map.
  // هذه الدالة مفيدة عند قراءة البيانات من قاعدة البيانات.
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      password: map['password'],
      fullName: map['fullName'],
      balance: map['balance'],
    );
  }
}
