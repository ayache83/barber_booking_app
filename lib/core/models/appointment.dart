class Appointment {
  final String id;
  final String shopId;
  final String clientId;
  final String customerName;
  final String serviceId;
  final String serviceName;
  final String? barberId;
  final String barberName;
  final DateTime scheduledAt;
  final String status;
  final double price;

  Appointment({
    required this.id,
    required this.shopId,
    required this.clientId,
    required this.customerName,
    required this.serviceId,
    required this.serviceName,
    this.barberId,
    required this.barberName,
    required this.scheduledAt,
    required this.status,
    required this.price,
  });

  factory Appointment.fromMap(Map<String, dynamic> map) {
    String sName = 'خدمة';
    String sId = map['serviceid'] ?? map['service_id'] ?? '';

    if (map['barber_shops'] != null) {
      final shopData = map['barber_shops'] as Map<String, dynamic>;
      if (sId.isNotEmpty && shopData['services'] != null) {
        final services = shopData['services'] as List;
        final service = services.firstWhere(
          (s) => s['id'] == sId,
          orElse: () => null,
        );
        if (service != null) {
          sName = service['name'] ?? 'خدمة';
        }
      }
    }

    if (sName == 'خدمة' && sId.isNotEmpty) {
      // If we don't have the join, just use the ID as name for now or keep 'خدمة'
    }

    return Appointment(
      id: map['id'] ?? '',
      shopId: map['barber_shop_id'] ?? map['barberid'] ?? '',
      clientId: map['userid'] ?? map['user_id'] ?? '',
      customerName:
          map['user_name'] ?? map['customer_name'] ?? map['userid'] ?? 'عميل',
      serviceId: sId,
      serviceName: sName,
      barberId: map['barber_id'] ?? map['barberid'],
      barberName: map['barber_name'] ?? 'الحلاق',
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
      'serviceid': serviceId,
      'barber_id': barberId,
      'appointmentdate': scheduledAt.toIso8601String(),
      'status': status,
      'price': price,
    };
  }
}
