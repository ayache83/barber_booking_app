import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/dashboard_provider.dart';
import '../../../../core/providers/barber_shop_provider.dart';

class BarberPerformanceReportsScreen extends StatefulWidget {
  const BarberPerformanceReportsScreen({super.key});

  @override
  State<BarberPerformanceReportsScreen> createState() =>
      _BarberPerformanceReportsScreenState();
}

class _BarberPerformanceReportsScreenState
    extends State<BarberPerformanceReportsScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['هذا الأسبوع', 'هذا الشهر', 'آخر 30 يوم'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchData();
    });
  }

  void _fetchData() {
    final shopProvider = Provider.of<BarberShopProvider>(
      context,
      listen: false,
    );
    final dashboardProvider = Provider.of<DashboardProvider>(
      context,
      listen: false,
    );

    if (shopProvider.shop == null) return;

    DateTime now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;

    switch (_selectedFilterIndex) {
      case 0: // This Week
        startDate = now.subtract(Duration(days: now.weekday));
        break;
      case 1: // This Month
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 2: // Last 30 Days
        startDate = now.subtract(const Duration(days: 30));
        break;
      default:
        startDate = now.subtract(const Duration(days: 7));
    }

    dashboardProvider.fetchPerformanceData(
      shopProvider.shop!.id,
      startDate,
      endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);

    if (dashboardProvider.isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF121212),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'تقارير الأداء',
            style: TextStyle(
              fontFamily: 'Cairo',
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final stats = dashboardProvider.shopPerformance ?? {};
    // staffPerformanceStats is accessed directly in the list builder
    final shopProvider = Provider.of<BarberShopProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'تقارير الأداء',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Filter
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final isSelected = index == _selectedFilterIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedFilterIndex = index);
                      _fetchData();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF2196F3)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected
                            ? null
                            : Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        _filters[index],
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 25),

            // Revenue Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'إجمالي الإيرادات',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${stats['total_revenue'] ?? 0}\$',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.black,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildMiniStatCard(
                    title: 'متوسط التقييم',
                    value:
                        '${(stats['avg_rating'] as num?)?.toStringAsFixed(1) ?? '0.0'} ⭐',
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildMiniStatCard(
                    title: 'المواعيد',
                    value: '${stats['total_appointments'] ?? 0}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Staff Header
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'أداء طاقم العمل',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // Staff List
            if (shopProvider.shop?.barbers == null ||
                shopProvider.shop!.barbers.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  "لا توجد بيانات للطاقم حالياً",
                  style: TextStyle(color: Colors.grey, fontFamily: 'Cairo'),
                ),
              ),

            ...(shopProvider.shop?.barbers ?? []).map((barber) {
              // Lookup stats for this barber from the map using barber ID
              final stats =
                  dashboardProvider.staffPerformanceStats[barber.id] ?? {};

              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: _buildStaffCard(
                  name: barber.name,
                  role: barber
                      .specialty, // assuming specialty exists on Barber model
                  bookings: stats['appointment_count'] ?? 0,
                  revenue: '${stats['total_revenue'] ?? 0}',
                  rating:
                      '${(stats['avg_rating'] as num?)?.toStringAsFixed(1) ?? 0.0}',
                  // Use dummy chart for now as discussed
                  chartData: [0.5, 0.4, 0.6, 0.3, 0.7, 0.5, 0.6],
                  imageUrl: barber.imageUrl,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStatCard({required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Cairo',
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStaffCard({
    required String name,
    required String role,
    required int bookings,
    required String revenue,
    required String rating,
    required List<double> chartData,
    String? imageUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$revenue\$',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                  Text(
                    '$rating ⭐',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '$role • $bookings حجوزات',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.blueGrey,
                    backgroundImage: imageUrl != null
                        ? NetworkImage(imageUrl)
                        : null,
                    child: imageUrl == null
                        ? const Icon(Icons.person, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 60,
            width: double.infinity,
            child: CustomPaint(
              painter: SimpleChartPainter(data: chartData, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}

class SimpleChartPainter extends CustomPainter {
  final List<double> data;
  final Color color;

  SimpleChartPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    final widthStep = size.width / (data.length - 1);
    final height = size.height;

    path.moveTo(0, height * (1 - data[0]));

    for (int i = 1; i < data.length; i++) {
      final x = widthStep * i;
      final y = height * (1 - data[i]);

      final prevX = widthStep * (i - 1);
      final prevY = height * (1 - data[i - 1]);

      final controlPointX1 = prevX + widthStep / 2;
      final controlPointY1 = prevY;

      final controlPointX2 = x - widthStep / 2;
      final controlPointY2 = y;

      path.cubicTo(
        controlPointX1,
        controlPointY1,
        controlPointX2,
        controlPointY2,
        x,
        y,
      );
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
