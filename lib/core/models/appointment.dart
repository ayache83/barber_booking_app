class Appointment {
  final String id;
  final String shopId;
  final String clientId;
  final String customerName;
  final String serviceName;
  final String barberName;
  final DateTime scheduledAt;
  final String status;
  final double price;

  Appointment({
    required this.id,
    required this.shopId,
    required this.clientId,
    required this.customerName,
    required this.serviceName,
    required this.barberName,
    required this.scheduledAt,
    required this.status,
    required this.price,
  });

  factory Appointment.fromMap(Map<String, dynamic> map) {
    // Extract shop name from joined barber_shops if available
    String sName = 'خدمة';

    if (map['barber_shops'] != null) {
      final shopData = map['barber_shops'] as Map<String, dynamic>;

      // Try to find service name in the shop's services list using the ID
      final serviceId = map['service_id'] ?? map['serviceid'];
      if (serviceId != null && shopData['services'] != null) {
        final services = shopData['services'] as List;
        final service = services.firstWhere(
          (s) => s['id'] == serviceId,
          orElse: () => null,
        );
        if (service != null) {
          sName = service['name'] ?? 'خدمة';
        }
      }
    }

    if (sName == 'خدمة') {
      sName = map['service_id'] ?? map['serviceid'] ?? 'خدمة';
    }

    return Appointment(
      id: map['id'] ?? '',
      shopId: map['barber_shop_id'] ?? map['barberid'] ?? '',
      clientId: map['userid'] ?? map['user_id'] ?? '',
      customerName:
          map['user_name'] ?? map['customer_name'] ?? map['userid'] ?? 'عميل',
      serviceName: sName,
      barberName:
          map['barber_name'] ?? map['barber_id'] ?? map['barberid'] ?? 'الحلاق',
      scheduledAt: DateTime.parse(
        map['appointment_date'] ??
            map['appointmentdate'] ??
            DateTime.now().toIso8601String(),
      ),
      status: map['status'] ?? 'pending',
      price: (map['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barber_shop_id': shopId,
      'userid': clientId,
      'serviceid': serviceName,
      'barber_id': barberName,
      'appointmentdate': scheduledAt.toIso8601String(),
      'status': status,
      'price': price,
    };
  }
}
