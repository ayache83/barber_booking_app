class DailyStats {
  final String id;
  final String shopId;
  final DateTime date;
  final double totalEarnings;
  final int completedAppointments;
  final int totalAppointments;
  final int totalCustomers;
  final double customerGrowth;
  final String mostRequestedService;

  DailyStats({
    required this.id,
    required this.shopId,
    required this.date,
    required this.totalEarnings,
    required this.completedAppointments,
    required this.totalAppointments,
    required this.totalCustomers,
    required this.customerGrowth,
    required this.mostRequestedService,
  });

  factory DailyStats.fromMap(Map<String, dynamic> map) {
    return DailyStats(
      id: map['id'] ?? '',
      shopId: map['barber_shop_id'] ?? '',
      date: DateTime.parse(
        map['stat_date'] ?? DateTime.now().toIso8601String(),
      ),
      totalEarnings: (map['total_revenue'] ?? 0).toDouble(),
      completedAppointments: map['completed_appointments'] ?? 0,
      totalAppointments: map['total_appointments'] ?? 0,
      totalCustomers: map['total_customers'] ?? 0,
      customerGrowth: 0.0, // غير موجود في قاعدة البيانات حالياً
      mostRequestedService: map['most_requested_service'] ?? 'لا يوجد',
    );
  }
}
