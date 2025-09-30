// lib/features/home/home_screen.dart

// استيراد مكتبات فلاتر الأساسية وحزم خارجية.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// استيراد الـ Providers وملفات الشاشات الأخرى من المشروع.
import '../../core/providers/user_provider.dart';
import '../auth/auth_screen.dart';
import '../transactions/transactions_screen.dart';
import '../transfer/transfer_screen.dart';
import '../top_up/top_up_screen.dart';
import '../bill_payment/bill_payment_screen.dart';
import '../merchant_payment/merchant_payment_screen.dart';
import '../cash_withdrawal/cash_withdrawal_screen.dart';
import '../settings/settings_screen.dart';
import '../exchange/exchange_rates_screen.dart';

// الشاشة الرئيسية للتطبيق، وهي StatelessWidget لأن حالتها تدار بواسطة Provider.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold هو الهيكل الأساسي للصفحة.
    return Scaffold(
      // AppBar هو الشريط العلوي للتطبيق.
      appBar: AppBar(
        // elevation: 0 يجعل الشريط العلوي بدون ظل، ليبدو مدمجًا مع جسم الصفحة.
        elevation: 0,
        // عنوان الصفحة.
        title: Text('محفظتي',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        // actions هي قائمة الأيقونات التي تظهر على يمين العنوان.
        actions: [
          // أيقونة الإعدادات.
          IconButton(
              // ✅ **تصحيح #1:** تم حذف `color` من هنا.
              // الأيقونة الآن ستأخذ لونها تلقائيًا من `iconTheme` الذي عرفناه في `theme_provider.dart`.
              // ستكون سوداء في الوضع الفاتح، وبيضاء في الوضع الداكن.
              icon: const Icon(Icons.settings),
              onPressed: () {
                // عند الضغط، يتم الانتقال إلى شاشة الإعدادات.
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const SettingsScreen()));
              }),
          // أيقونة تسجيل الخروج.
          IconButton(
            // ✅ **تصحيح #2:** تم حذف `color` من هنا أيضًا لنفس السبب.
            icon: const Icon(Icons.logout),
            onPressed: () {
              // عند الضغط، تظهر نافذة حوار لتأكيد الخروج.
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('تسجيل الخروج'),
                  content: const Text('هل أنت متأكد؟'),
                  actions: [
                    TextButton(
                        child: const Text('إلغاء'),
                        onPressed: () => Navigator.of(ctx).pop()),
                    TextButton(
                      child: const Text('خروج'),
                      onPressed: () {
                        // إغلاق نافذة الحوار.
                        Navigator.of(ctx).pop();
                        // استدعاء دالة الخروج من UserProvider.
                        Provider.of<UserProvider>(context, listen: false)
                            .logout();
                        // استبدال الشاشة الحالية بشاشة المصادقة.
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (context) => const AuthScreen()),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      // جسم الصفحة، يستخدم Consumer للاستماع لبيانات المستخدم.
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          // إذا كانت بيانات المستخدم لا تزال قيد التحميل، أظهر مؤشر تحميل.
          if (userProvider.currentUser == null) {
            return const Center(child: CircularProgressIndicator());
          }
          // عند وصول البيانات، احفظها في متغير.
          final currentUser = userProvider.currentUser!;

          // RefreshIndicator يسمح للمستخدم بالسحب للأسفل لتحديث البيانات.
          return RefreshIndicator(
            onRefresh: () => userProvider.refreshUserData(),
            // ListView يجعل المحتوى قابلًا للتمرير.
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // رسالة ترحيبية.
                Text('مرحباً بعودتك،',
                    // ✅ **تصحيح #3:** تم حذف اللون الثابت `Colors.grey[600]`.
                    // النص الآن سيستخدم اللون الافتراضي للنصوص في الثيم،
                    // والذي يكون داكنًا على خلفية فاتحة، وفاتحًا على خلفية داكنة.
                    style: GoogleFonts.cairo(fontSize: 18)),
                // اسم المستخدم.
                Text(currentUser.fullName,
                    style: GoogleFonts.cairo(
                        fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                // كارت عرض الرصيد.
                _BalanceCard(balance: currentUser.balance),
                const SizedBox(height: 30),
                // عنوان قسم الخدمات.
                Text('خدماتنا',
                    style: GoogleFonts.cairo(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                // شبكة عرض أيقونات الخدمات.
                const _ServicesGrid(),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ويدجت خاص لعرض كارت الرصيد.
class _BalanceCard extends StatefulWidget {
  final double balance;
  const _BalanceCard({required this.balance});

  @override
  State<_BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<_BalanceCard> {
  // متغير لتتبع حالة ظهور الرصيد (مرئي أو مخفي).
  bool _isBalanceVisible = true;

  // دالة لتبديل حالة الظهور.
  void _toggleVisibility() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // تدرج لوني يستخدم ألوان الثيم الأساسية. هذا الكود سليم.
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColorDark
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان "الرصيد الحالي".
          Text('الرصيد الحالي',
              // هذا اللون الأبيض مناسب لأنه دائمًا فوق خلفية الكارت الملونة. لا داعي لتغييره.
              style: GoogleFonts.cairo(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // نص الرصيد.
              Text(
                _isBalanceVisible
                    ? '${widget.balance.toStringAsFixed(2)} ريال'
                    : '********',
                // اللون الأبيض هنا مناسب أيضًا.
                style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold),
              ),
              // أيقونة إظهار/إخفاء الرصيد.
              IconButton(
                // اللون الأبيض هنا مناسب لأنه دائمًا فوق خلفية الكارت.
                icon: Icon(
                    _isBalanceVisible ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white),
                onPressed: _toggleVisibility,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ويدجت لعرض شبكة الخدمات.
class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  @override
  Widget build(BuildContext context) {
    // قائمة تحتوي على بيانات كل خدمة (الأيقونة، الاسم، والشاشة).
    final List<Map<String, dynamic>> services = [
      {
        'icon': Icons.swap_horiz,
        'label': 'تحويل',
        'screen': const TransferScreen()
      },
      {
        'icon': Icons.phone_android,
        'label': 'شحن رصيد',
        'screen': const TopUpScreen()
      },
      {
        'icon': Icons.receipt_long,
        'label': 'دفع فواتير',
        'screen': const BillPaymentScreen()
      },
      {
        'icon': Icons.store,
        'label': 'دفع لمتاجر',
        'screen': const MerchantPaymentScreen()
      },
      {
        'icon': Icons.money,
        'label': 'سحب نقدي',
        'screen': const CashWithdrawalScreen()
      },
      {
        'icon': Icons.history,
        'label': 'العمليات',
        'screen': const TransactionsScreen()
      },
      {
        'icon': Icons.show_chart,
        'label': 'أسعار الصرف',
        'screen': const ExchangeRatesScreen()
      },
    ];

    // GridView.builder يبني الشبكة بكفاءة.
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return _ServiceIcon(
          icon: service['icon'],
          label: service['label'],
          onTap: () {
            Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => service['screen']));
          },
        );
      },
    );
  }
}

// ويدجت خاص بكل أيقونة خدمة في الشبكة.
class _ServiceIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ServiceIcon(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          // لون خلفية الأيقونة سيأتي من الثيم (فاتح أو داكن).
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ✅ **تصحيح #4:** تم تغيير اللون الثابت `Theme.of(context).primaryColor`
            // إلى `Theme.of(context).iconTheme.color`.
            // هذا هو التغيير الأهم. الآن، لون أيقونات الخدمات سيأتي مباشرة من إعدادات الثيم
            // التي حددناها (أبيض في الوضع الداكن، وأسود في الوضع الفاتح).
            Icon(icon, size: 36, color: Theme.of(context).iconTheme.color),
            const SizedBox(height: 8),
            // نص اسم الخدمة.
            Text(label,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                    fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
