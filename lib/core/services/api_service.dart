// lib/core/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

// كلاس لإدارة كل ما يتعلق بالتعامل مع واجهات برمجة التطبيقات (APIs ).
class ApiService {
  // الرابط الأساسي للـ API الذي سنستخدمه.
  // ملاحظة: هذا المفتاح المجاني قد يتوقف. في تطبيق حقيقي، يجب استخدام مفتاح خاص.
  static const String _baseUrl = 'https://v6.exchangerate-api.com/v6/';
  static const String _apiKey =
      '49d114a7c53e8ecdafd79e1b'; // استبدل هذا بمفتاحك الخاص

  // دالة لجلب أحدث أسعار الصرف مقابل الريال اليمني (YER ).
  static Future<Map<String, dynamic>> getLatestRates() async {
    // بناء الرابط الكامل للطلب.
    final url = Uri.parse('$_baseUrl$_apiKey/latest/YER');

    try {
      // إرسال طلب GET إلى الرابط وانتظار الرد.
      final response = await http.get(url);

      // التحقق مما إذا كان الطلب ناجحًا (status code 200).
      if (response.statusCode == 200) {
        // إذا نجح، قم بتحويل النص (JSON) القادم من الرد إلى خريطة (Map).
        final data = json.decode(response.body);
        // التحقق من أن الرد يحتوي على مفتاح "conversion_rates".
        if (data != null && data['result'] == 'success') {
          return data['conversion_rates'];
        } else {
          // إذا كان شكل الرد غير متوقع.
          throw Exception('Failed to parse exchange rates');
        }
      } else {
        // إذا فشل الطلب (مثل خطأ 404 أو 500).
        throw Exception(
            'Failed to load exchange rates: ${response.statusCode}');
      }
    } catch (e) {
      // إذا حدث خطأ في الشبكة (مثل عدم وجود إنترنت).
      throw Exception('Failed to connect to the network: $e');
    }
  }
}
