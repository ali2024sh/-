// lib/core/database/database_helper.dart

// استيراد مكتبة sqflite للتعامل مع قاعدة البيانات.
import 'package:sqflite/sqflite.dart';
// استيراد مكتبة path للمساعدة في تحديد مسار قاعدة البيانات.
import 'package:path/path.dart';

// تعريف الكلاس المسؤول عن إدارة قاعدة البيانات.
class DatabaseHelper {
  // أسماء ثابتة لقاعدة البيانات والجداول والأعمدة لتجنب الأخطاء الإملائية.
  static const _databaseName = "EWallet.db";
  static const _databaseVersion = 2;

  static const tableUsers = 'users'; // اسم جدول المستخدمين.
  static const tableTransactions = 'transactions'; // اسم جدول العمليات.

  // المُنشئ الخاص (private constructor) لمنع إنشاء نسخ متعددة من هذا الكلاس.
  DatabaseHelper._privateConstructor();
  // إنشاء نسخة وحيدة وثابتة (singleton instance) من الكلاس.
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  // متغير لتخزين كائن قاعدة البيانات المفتوحة.
  static Database? _database;

  // دالة getter للوصول إلى قاعدة البيانات.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // دالة لتهيئة قاعدة البيانات (إنشاء الملف وفتح الاتصال).
  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path,
        version: _databaseVersion, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  // دالة يتم استدعاؤها عند إنشاء قاعدة البيانات لأول مرة.
  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $tableUsers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            fullName TEXT NOT NULL,
            balance REAL NOT NULL
          )
          ''');
    await db.execute('''
          CREATE TABLE $tableTransactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER NOT NULL,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            description TEXT NOT NULL,
            date TEXT NOT NULL,
            FOREIGN KEY (userId) REFERENCES $tableUsers (id)
          )
          ''');
  }

  // دالة يتم استدعاؤها عند تحديث إصدار قاعدة البيانات.
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
          CREATE TABLE $tableTransactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER NOT NULL,
            type TEXT NOT NULL,
            amount REAL NOT NULL,
            description TEXT NOT NULL,
            date TEXT NOT NULL,
            FOREIGN KEY (userId) REFERENCES $tableUsers (id)
          )
          ''');
    }
  }

  // --- دوال العمليات على جدول المستخدمين (Users) ---

  Future<int> insertUser(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert(tableUsers, row);
  }

  Future<int> updateUser(Map<String, dynamic> row) async {
    Database db = await instance.database;
    int id = row['id'];
    return await db.update(tableUsers, row, where: 'id = ?', whereArgs: [id]);
  }

  // ✅ **تصحيح #1:** تم تغيير اسم الدالة من `getUserByUsername` إلى `getUserByPhoneNumber`.
  // بما أن عمود `username` أصبح يحتوي على رقم الهاتف، فهذه الدالة ستقوم بالبحث باستخدام رقم الهاتف.
  // تم الاحتفاظ بالاسم القديم `getUserByUsername` في دالة منفصلة للاستخدامات الأخرى.
  Future<Map<String, dynamic>?> getUserByPhoneNumber(String phoneNumber) async {
    Database db = await instance.database;
    // الاستعلام لا يزال يستخدم عمود `username` لأننا قررنا تخزين رقم الهاتف فيه.
    List<Map<String, dynamic>> maps = await db
        .query(tableUsers, where: 'username = ?', whereArgs: [phoneNumber]);
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  // تم الإبقاء على هذه الدالة في حال احتجناها للبحث بالاسم في أماكن أخرى (مثل التحويل).
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db
        .query(tableUsers, where: 'username = ?', whereArgs: [username]);
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  // --- دوال العمليات على جدول العمليات (Transactions) ---

  Future<int> insertTransaction(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert(tableTransactions, row);
  }

  Future<List<Map<String, dynamic>>> getTransactionsForUser(int userId) async {
    Database db = await instance.database;
    return await db.query(tableTransactions,
        where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
  }
}
