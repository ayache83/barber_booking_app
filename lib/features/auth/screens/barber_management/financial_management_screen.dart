import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;
import '../../../../core/providers/barber_shop_provider.dart';

class FinancialManagementScreen extends StatefulWidget {
  const FinancialManagementScreen({super.key});

  @override
  State<FinancialManagementScreen> createState() =>
      _FinancialManagementScreenState();
}

class _FinancialManagementScreenState extends State<FinancialManagementScreen> {
  // Toggle for VIEW mode, defaults to what the shop actually is, or monthly if null
  bool _isMonthlySubscriptionView = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final provider = Provider.of<BarberShopProvider>(context, listen: false);
    await provider.fetchShop(); // Ensure fresh data
    await provider.fetchPaymentHistory();

    if (provider.shop != null) {
      if (mounted) {
        setState(() {
          _isMonthlySubscriptionView =
              provider.shop!.subscriptionMode == 'monthly';
        });
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181611),
      appBar: AppBar(
        backgroundColor: const Color(0xFF181611),
        elevation: 0,
        title: const Text(
          'الإدارة المالية',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<BarberShopProvider>(
        builder: (context, provider, child) {
          if (_isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00C853)),
            );
          }

          final shop = provider.shop;
          if (shop == null) {
            return const Center(
              child: Text(
                'لا توجد بيانات للمحل',
                style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Toggle Switch
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(
                              () => _isMonthlySubscriptionView = false,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !_isMonthlySubscriptionView
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'نسبة لكل عميل',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.bold,
                                  color: !_isMonthlySubscriptionView
                                      ? const Color(0xFF4CAF50)
                                      : Colors.white54,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(
                              () => _isMonthlySubscriptionView = true,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: _isMonthlySubscriptionView
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'اشتراك شهري',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.bold,
                                  color: _isMonthlySubscriptionView
                                      ? Colors.black
                                      : Colors.white54,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Content View
                  if (_isMonthlySubscriptionView)
                    _buildMonthlySubscriptionView(provider)
                  else
                    _buildPercentageSystemView(provider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthlySubscriptionView(BarberShopProvider provider) {
    final shop = provider.shop!;
    // Use shop data or defaults
    final price = shop.subscriptionPrice;
    final isMonthlyActive =
        shop.subscriptionMode == 'monthly' && shop.isSubscriptionActive;
    final expiryDate = shop.subscriptionExpiryDate;

    // Format date
    String formattedExpiry = expiryDate != null
        ? intl.DateFormat('dd MMMM yyyy', 'ar').format(expiryDate)
        : 'غير محدد';
    String expiryTime = expiryDate != null
        ? intl.DateFormat('hh:mm a', 'ar').format(expiryDate)
        : '--:--';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Green Active Plan Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isMonthlyActive
                  ? [const Color(0xFF00C853), const Color(0xFF64DD17)]
                  : [Colors.grey.shade700, Colors.grey.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Center(
                child: Icon(
                  Icons.account_balance_wallet,
                  size: 60,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isMonthlyActive ? 'نشط' : 'غير نشط',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Text(
                    'الخطة الحالية',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Text(
                    '  / شهر',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const Text(
                    'ر.س',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ' ${price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                shop.subscriptionMode == 'monthly'
                    ? 'نظام الاشتراك الشهري الحالي'
                    : 'النظام الحالي: نسبة',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              if (shop.subscriptionMode != 'monthly')
                SizedBox(
                  width: 140,
                  child: ElevatedButton(
                    onPressed: () =>
                        _updateSubscriptionMode(provider, 'monthly'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF00C853),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'التحويل للشهري',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 30),

        // Renewal Details
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: const [
            Text(
              'تفاصيل التجديد',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.calendar_today, color: Color(0xFF00C853)),
          ],
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'تاريخ التجديد القادم',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'سيتم سحب المبلغ تلقائياً',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedExpiry,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      expiryTime,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: Color(0xFF00C853),
                  size: 30,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),

        // Payment History
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            'سجل المدفوعات',
            style: TextStyle(
              fontFamily: 'Cairo',
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),

        if (provider.paymentHistory.isEmpty)
          const Center(
            child: Text(
              'لا يوجد سجل مدفوعات',
              style: TextStyle(color: Colors.grey, fontFamily: 'Cairo'),
            ),
          )
        else
          ...provider.paymentHistory.take(5).map((payment) {
            final date =
                DateTime.tryParse(payment['payment_date'].toString()) ??
                DateTime.now();
            final formattedDate = intl.DateFormat(
              'dd MMMM yyyy',
              'ar',
            ).format(date);
            return _buildPaymentHistoryItem(
              'تم الدفع', // You could differentiate types here
              formattedDate,
              '${payment['amount']} ر.س',
            );
          }),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildPaymentHistoryItem(String title, String date, String amount) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const Text(
                'ناجحة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Color(0xFF00C853),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                date,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.receipt_long, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentageSystemView(BarberShopProvider provider) {
    // For now, these stats could come from DashboardProvider, but we'll mock them or hook properly later.
    // Provider doesn't strictly have 'commission' fields yet in 'shop'.
    // We added 'commissionRate' to shop.
    final shop = provider.shop!;
    final commissionRate = shop.commissionRate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                title: 'العمولة المستحقة',
                value: '0 ر.س', // Needs aggregation query
                subtitle: 'مستحق الدفع',
                color: const Color(0xFF00C853),
                isDark: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                title: 'إجمالي المبيعات',
                value: '0 ر.س', // Needs aggregation query
                subtitle: 'الشهر الحالي',
                color: const Color(0xFFE8F5E9),
                isDark: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                title: 'صافي الربح',
                value: '0 ر.س',
                subtitle: 'بعد خصم العمولة',
                color: Colors.white,
                isDark: false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                title: 'نسبة العمولة',
                value: '%${commissionRate.toStringAsFixed(0)}',
                subtitle: 'لكل عملية',
                color: Colors.white,
                isDark: false,
                valueColor: const Color(0xFF00C853),
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        if (shop.subscriptionMode != 'commission')
          Center(
            child: ElevatedButton(
              onPressed: () => _updateSubscriptionMode(provider, 'commission'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'التحويل لنظام العمولة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

        const SizedBox(height: 30),
      ],
    );
  }

  Future<void> _updateSubscriptionMode(
    BarberShopProvider provider,
    String mode,
  ) async {
    if (provider.shop == null) return;

    final shop = provider.shop!;

    // Case: Switching FROM Monthly TO Commission
    if (mode == 'commission' && shop.subscriptionMode == 'monthly') {
      final expiry = shop.subscriptionExpiryDate;
      // Show warning if there's a valid future expiry OR if the shop is currently marked as active
      if (expiry != null &&
          (expiry.isAfter(DateTime.now()) || shop.isSubscriptionActive)) {
        final formattedDate = intl.DateFormat(
          'dd MMMM yyyy (hh:mm a)',
          'ar',
        ).format(expiry);

        final confirm = await showDialog<bool>(
          context: context,
          barrierDismissible: false, // Force user to choose
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'تأكيد تغيير نظام الدفع',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 10),
                Icon(Icons.warning_amber_rounded, color: Colors.orange),
              ],
            ),
            content: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                'لقد اخترت التحويل لنظام العمولة (النسبة).\n\nبما أن لديك اشتراكاً جارياً حالياً، يرجى العلم أن:\n• لن يتم خصم أي عمولة من حجوزاتك الآن.\n• سيبدأ نظام النسبة في العمل فقط بعد انتهاء اشتراكك في: $formattedDate.\n\nهل أنت متأكد من رغبتك في حفظ هذا التغيير؟',
                style: const TextStyle(
                  color: Colors.white70,
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'التراجع',
                  style: TextStyle(color: Colors.grey, fontFamily: 'Cairo'),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00C853),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'تأكيد وحفظ',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );

        if (confirm != true) return;
      }
    }

    // Proceed with update
    setState(() => _isLoading = true);
    try {
      final updatedShop = shop.copyWith(subscriptionMode: mode);
      await provider.updateBarberShopInDatabase(updatedShop);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF00C853),
            content: Text(
              mode == 'commission'
                  ? 'تم ضبط النظام على النسبة (سيفعل بعد انتهاء الاشتراك)'
                  : 'تم التحويل لنظام الاشتراك الشهري بنجاح',
              style: const TextStyle(fontFamily: 'Cairo'),
              textAlign: TextAlign.right,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'حدث خطأ أثناء تحديث البيانات',
              textAlign: TextAlign.right,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required bool isDark,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 140,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: !isDark
            ? Border.all(color: Colors.grey.withValues(alpha: 0.2))
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Cairo',
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Cairo',
                color: valueColor ?? (isDark ? Colors.white : Colors.black),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'Cairo',
              color: isDark ? Colors.white70 : Colors.green[700],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
