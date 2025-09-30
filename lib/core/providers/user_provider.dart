// lib/core/providers/user_provider.dart

import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../models/transaction_model.dart' as model;

class UserProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // ✅ **تصحيح #2:** تم تحديث توقيع الدالة (signature) لتستقبل `phoneNumber` بدلاً من `username`.
  // دالة لتسجيل دخول المستخدم.
  Future<bool> login(String phoneNumber, String password) async {
    final dbHelper = DatabaseHelper.instance;
    // ✅ **تصحيح #3:** تم استدعاء الدالة الجديدة `getUserByPhoneNumber`.
    // البحث عن المستخدم في قاعدة البيانات باستخدام رقم الهاتف.
    final userMap = await dbHelper.getUserByPhoneNumber(phoneNumber);

    // التحقق إذا تم العثور على المستخدم وكلمة المرور مطابقة.
    if (userMap != null && userMap['password'] == password) {
      _currentUser = User.fromMap(userMap);
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // دالة لتحديث بيانات المستخدم من قاعدة البيانات.
  Future<void> refreshUserData() async {
    if (_currentUser != null) {
      final dbHelper = DatabaseHelper.instance;
      // ✅ **تصحيح #4:** تحديث البيانات سيتم أيضًا باستخدام رقم الهاتف المخزن في `_currentUser.username`.
      final userMap =
          await dbHelper.getUserByPhoneNumber(_currentUser!.username);
      if (userMap != null) {
        _currentUser = User.fromMap(userMap);
        notifyListeners();
      }
    }
  }

  // دالة لتنفيذ عملية التحويل المالي.
  // ملاحظة: هذه الدالة لا تزال تبحث عن المستلم باسم المستخدم (رقم الهاتف).
  // إذا أردت السماح بالبحث بالاسم الكامل، ستحتاج لتعديل إضافي هنا.
  Future<void> performTransfer({
    required String recipientUsername, // هذا الآن يجب أن يكون رقم هاتف المستلم
    required double amount,
    required String senderFullName,
  }) async {
    _setLoading(true);

    try {
      final dbHelper = DatabaseHelper.instance;
      // البحث عن المستلم باستخدام رقم هاتفه.
      final recipientMap =
          await dbHelper.getUserByPhoneNumber(recipientUsername);
      final recipientUser = User.fromMap(recipientMap!);

      await dbHelper.database.then((db) async {
        await db.transaction((txn) async {
          // تحديث رصيد المرسل.
          final senderNewBalance = _currentUser!.balance - amount;
          await txn.update(
              DatabaseHelper.tableUsers, {'balance': senderNewBalance},
              where: 'id = ?', whereArgs: [_currentUser!.id]);

          // تحديث رصيد المستلم.
          final recipientNewBalance = recipientUser.balance + amount;
          await txn.update(
              DatabaseHelper.tableUsers, {'balance': recipientNewBalance},
              where: 'id = ?', whereArgs: [recipientUser.id]);

          // تسجيل العمليات.
          await txn.insert(
              DatabaseHelper.tableTransactions,
              model.Transaction(
                      userId: _currentUser!.id!,
                      type: 'تحويل صادر',
                      amount: amount,
                      description: 'تحويل إلى ${recipientUser.fullName}',
                      date: DateTime.now())
                  .toMap());

          await txn.insert(
              DatabaseHelper.tableTransactions,
              model.Transaction(
                      userId: recipientUser.id!,
                      type: 'تحويل وارد',
                      amount: amount,
                      description: 'استلام من $senderFullName',
                      date: DateTime.now())
                  .toMap());
        });
      });

      await refreshUserData();
    } finally {
      _setLoading(false);
    }
  }

  // دالة عامة لتنفيذ العمليات البسيطة (شحن، دفع، سحب).
  Future<void> performSimpleTransaction({
    required double amount,
    required String type,
    required String description,
  }) async {
    _setLoading(true);

    try {
      final dbHelper = DatabaseHelper.instance;
      final newBalance = (type == 'شحن رصيد')
          ? _currentUser!.balance + amount
          : _currentUser!.balance - amount;

      await dbHelper
          .updateUser({'id': _currentUser!.id, 'balance': newBalance});

      final transaction = model.Transaction(
        userId: _currentUser!.id!,
        type: type,
        amount: amount,
        description: description,
        date: DateTime.now(),
      );
      await dbHelper.insertTransaction(transaction.toMap());

      await refreshUserData();
    } finally {
      _setLoading(false);
    }
  }
}
