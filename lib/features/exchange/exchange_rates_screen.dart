// lib/features/exchange/exchange_rates_screen.dart

// استيراد مكتبة flutter/material.dart.
import 'package:flutter/material.dart';
// استيراد مكتبة google_fonts.
import 'package:google_fonts/google_fonts.dart';

// استيراد خدمة API التي أنشأناها لجلب البيانات من الإنترنت.
import '../../core/services/api_service.dart';

// تعريف الواجهة كـ StatefulWidget لأننا نحتاج لإدارة حالة طلب الـ API.
// الحالة هنا هي `Future` الذي يحتوي على بيانات أسعار الصرف.
class ExchangeRatesScreen extends StatefulWidget {
  const ExchangeRatesScreen({super.key});

  @override
  State<ExchangeRatesScreen> createState() => _ExchangeRatesScreenState();
}

// كلاس الحالة (State) الخاص بـ ExchangeRatesScreen.
class _ExchangeRatesScreenState extends State<ExchangeRatesScreen> {
  // متغير من نوع `Future` لتخزين نتيجة طلب الـ API.
  // `late` تعني أننا سنقوم بتهيئته لاحقاً قبل استخدامه (في `initState`).
  late Future<Map<String, dynamic>> _ratesFuture;

  // قائمة بالعملات التي نهتم بعرض أسعارها مقابل الريال اليمني.
  final List<String> _targetCurrencies = ['USD', 'SAR', 'AED', 'EUR', 'OMR'];

  // `initState` هي دالة يتم استدعاؤها مرة واحدة فقط عند إنشاء الواجهة لأول مرة.
  @override
  void initState() {
    // استدعاء `super.initState()` هو أول شيء يجب فعله دائماً في `initState`.
    super.initState();
    // بدء عملية جلب البيانات عند فتح الشاشة.
    _ratesFuture = ApiService.getLatestRates();
  }

  // دالة لإعادة تحميل البيانات عند الضغط على زر التحديث.
  void _refreshRates() {
    // استدعاء `setState` لإعلام فلاتر بأن الحالة قد تغيرت.
    setState(() {
      // إعادة تعيين `_ratesFuture` بطلب API جديد.
      // هذا سيؤدي إلى إعادة بناء `FutureBuilder` في الواجهة.
      _ratesFuture = ApiService.getLatestRates();
    });
  }

  // دالة `build` لبناء الواجهة.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('أسعار الصرف',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        // `actions` هي قائمة من الويدجتس تظهر على يمين العنوان.
        actions: [
          // زر أيقونة لتحديث البيانات يدوياً.
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshRates, // عند الضغط، استدعاء دالة التحديث.
          ),
        ],
      ),
      // `FutureBuilder` هو ويدجت رائع لبناء الواجهة بناءً على حالة `Future`.
      // يقوم بإعادة بناء نفسه تلقائياً عند تغير حالة الـ Future (تحميل، نجاح، خطأ).
      body: FutureBuilder<Map<String, dynamic>>(
        // `future` هو الـ Future الذي يتم مراقبته.
        future: _ratesFuture,
        // `builder` هي دالة يتم استدعاؤها في كل مرة تتغير فيها حالة الـ Future.
        // `snapshot` يحتوي على معلومات حول حالة الـ Future (بيانات، خطأ، حالة الاتصال).
        builder: (context, snapshot) {
          // الحالة 1: الطلب لا يزال قيد التنفيذ (waiting).
          if (snapshot.connectionState == ConnectionState.waiting) {
            // عرض مؤشر تحميل دائري في وسط الشاشة.
            return const Center(child: CircularProgressIndicator());
          }
          // الحالة 2: حدث خطأ أثناء تنفيذ الـ Future.
          else if (snapshot.hasError) {
            // عرض رسالة خطأ واضحة للمستخدم.
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'فشل تحميل البيانات: ${snapshot.error}\n\nالرجاء التأكد من اتصالك بالإنترنت والمحاولة مرة أخرى.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(fontSize: 16, color: Colors.red),
                ),
              ),
            );
          }
          // الحالة 3: الـ Future اكتمل بنجاح ويحتوي على بيانات.
          else if (snapshot.hasData) {
            // الحصول على البيانات (أسعار الصرف) من الـ snapshot.
            final rates = snapshot.data!;
            // `RefreshIndicator` يضيف ميزة "السحب للتحديث" إلى القائمة.
            return RefreshIndicator(
              onRefresh: () async =>
                  _refreshRates(), // عند السحب، استدعاء دالة التحديث.
              // `ListView` لعرض قائمة أسعار الصرف.
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // بطاقة توضح أن الأسعار مقابل الريال اليمني.
                  Card(
                    color: Theme.of(context).primaryColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'أسعار البيع مقابل 1 ريال يمني (YER)',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // استخدام `...` (spread operator) لتفكيك قائمة الويدجتس التي تم إنشاؤها بواسطة `map`.
                  ..._targetCurrencies.map((currency) {
                    // سعر الصرف الذي يأتي من الـ API هو كم "وحدة" من العملة الأجنبية تساوي 1 ريال يمني.
                    // مثال: "USD": 0.004
                    // لحساب كم ريال يمني يساوي 1 دولار، نقوم بالعملية الحسابية (1 / سعر الصرف).
                    // 1 / 0.004 = 250 ريال يمني.
                    final rate = 1 / (rates[currency] ?? 0);
                    // `Card` لكل عملة.
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        // `leading` هو الويدجت الذي يظهر في بداية الصف.
                        leading: CircleAvatar(
                          backgroundColor:
                              Theme.of(context).primaryColor.withOpacity(0.1),
                          child: Text(
                            currency, // رمز العملة (مثل USD).
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        // `title` هو النص الرئيسي.
                        title: Text('1 $currency يساوي',
                            style:
                                GoogleFonts.cairo(fontWeight: FontWeight.w600)),
                        // `trailing` هو الويدجت الذي يظهر في نهاية الصف.
                        trailing: Text(
                          // عرض السعر مع تحديد خانتين عشريتين فقط.
                          '${rate.toStringAsFixed(2)} YER',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
                    );
                  }).toList(), // تحويل الـ map إلى قائمة.
                ],
              ),
            );
          }
          // حالة غير متوقعة (إذا لم يكن هناك بيانات أو خطأ).
          else {
            return Center(
                child:
                    Text('لا توجد بيانات لعرضها', style: GoogleFonts.cairo()));
          }
        },
      ),
    );
  }
}
