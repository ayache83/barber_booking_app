import 'package:flutter/material.dart';
import '../models/barber_shop.dart';
import '../models/service.dart' as service_model;
import '../models/appointment.dart';
import '../services/supabase_service.dart';
import '../services/notification_service.dart';
import 'dart:developer' as developer;
import 'dart:typed_data';

class BarberShopProvider with ChangeNotifier {
  BarberShop? _shop;
  List<BarberShop> _barberShops = [];
  List<Map<String, dynamic>> _paymentHistory = [];
  List<Appointment> _userAppointments = [];
  final Set<String> _favoriteShopIds = {};

  BarberShop? get shop => _shop;
  List<BarberShop> get barberShops => _barberShops;
  List<Map<String, dynamic>> get paymentHistory => _paymentHistory;
  List<Appointment> get userAppointments => _userAppointments;
  Set<String> get favoriteShopIds => _favoriteShopIds;

  bool isFavorite(String shopId) {
    return _favoriteShopIds.contains(shopId);
  }

  void toggleFavorite(String shopId) {
    if (_favoriteShopIds.contains(shopId)) {
      _favoriteShopIds.remove(shopId);
    } else {
      _favoriteShopIds.add(shopId);
    }
    notifyListeners();
  }

  void setShop(BarberShop shop) {
    _shop = shop;
    notifyListeners();
  }

  // Fetch shop for current user
  Future<void> fetchShop() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await SupabaseService.client
          .from('barber_shops')
          .select('*, location_wkt:location::text')
          .eq('user_id', user.id)
          .maybeSingle();

      developer.log(
        'Fetched Shop Data (Refresh): $response',
      ); // Debug log restored

      if (response != null) {
        _shop = BarberShop.fromMap(response);
        notifyListeners();
      }
    } catch (e) {
      developer.log('Error fetching shop: $e');
    }
  }

  // Fetch all barber shops for clients
  Future<void> fetchBarberShops() async {
    try {
      final response = await SupabaseService.client
          .from('barber_shops')
          .select('*, location_wkt:location::text');

      final List<dynamic> data = response as List<dynamic>;
      _barberShops = data.map((json) => BarberShop.fromMap(json)).toList();
      notifyListeners();
    } catch (e) {
      developer.log('Error fetching barber shops: $e');
    }
  }

  Future<void> updateShop({
    required String name,
    required List<service_model.Service> services,
    required List<String> galleryImages,
    String? location,
    String? phone,
    String? logoUrl,
  }) async {
    if (_shop == null) {
      throw Exception('No shop data available');
    }

    final updatedShop = _shop!.copyWith(
      name: name,
      services: services,
      galleryImages: galleryImages,
      location: location,
      phone: phone,
      logoUrl: logoUrl,
    );

    await updateBarberShopInDatabase(updatedShop);
  }

  void addService(service_model.Service service) {
    if (_shop != null) {
      final updatedServices = List<service_model.Service>.from(_shop!.services)
        ..add(service);
      _shop = _shop!.copyWith(services: updatedServices);
      notifyListeners();
    }
  }

  void removeService(String serviceId) {
    if (_shop != null) {
      final updatedServices = _shop!.services
          .where((service) => service.id != serviceId)
          .toList();
      _shop = _shop!.copyWith(services: updatedServices);
      notifyListeners();
    }
  }

  void updateService(String serviceId, service_model.Service updatedService) {
    if (_shop != null) {
      final updatedServices = _shop!.services.map((service) {
        if (service.id == serviceId) {
          return updatedService;
        }
        return service;
      }).toList();
      _shop = _shop!.copyWith(services: updatedServices);
      notifyListeners();
    }
  }

  void addGalleryImage(String imagePath) {
    if (_shop != null) {
      final updatedImages = List<String>.from(_shop!.galleryImages)
        ..add(imagePath);
      _shop = _shop!.copyWith(galleryImages: updatedImages);
      notifyListeners();
    }
  }

  void removeGalleryImage(String imagePath) {
    if (_shop != null) {
      final updatedImages = _shop!.galleryImages
          .where((image) => image != imagePath)
          .toList();
      _shop = _shop!.copyWith(galleryImages: updatedImages);
      notifyListeners();
    }
  }

  Future<String?> uploadImage(
    String fileName,
    List<int> bytes,
    String bucket,
  ) async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return null;

    try {
      final uniqueFileName =
          '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final storagePath = '${user.id}/$uniqueFileName';

      await SupabaseService.client.storage
          .from(bucket)
          .uploadBinary(storagePath, Uint8List.fromList(bytes));

      final imageUrl = SupabaseService.client.storage
          .from(bucket)
          .getPublicUrl(storagePath);

      return imageUrl;
    } catch (e) {
      developer.log('Error uploading image: $e');
      return null;
    }
  }

  Future<bool> updateBarberShopInDatabase(BarberShop barberShop) async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return false;

    try {
      final data = barberShop.toMap();
      // user_id is important for RLS and identification
      data['user_id'] = user.id;

      // Handle location conversion to WKT (Well-Known Text) for PostGIS
      if (data['location'] is String &&
          (data['location'] as String).contains(',')) {
        try {
          final parts = (data['location'] as String).split(',');
          final lat = double.parse(parts[0]);
          final long = double.parse(parts[1]);
          // WKT format: POINT(longitude latitude)
          data['location'] = 'POINT($long $lat)';
        } catch (e) {
          developer.log('Error parsing location for DB update: $e');
          data['location'] = null;
        }
      }

      await SupabaseService.client.from('barber_shops').upsert(data);

      _shop = barberShop;
      notifyListeners();
      return true;
    } catch (e) {
      developer.log('Error updating barber shop: $e');
      rethrow;
    }
  }

  Future<void> fetchPaymentHistory() async {
    if (_shop == null) return;

    try {
      final response = await SupabaseService.client
          .from('shop_payments')
          .select()
          .eq('barber_shop_id', _shop!.id)
          .order('payment_date', ascending: false);

      _paymentHistory = List<Map<String, dynamic>>.from(response);
      notifyListeners();
    } catch (e) {
      developer.log('Error fetching payment history: $e');
    }
  }

  Future<bool> checkTimeSlotAvailability(
    String shopId,
    DateTime date,
    String time,
  ) async {
    try {
      // Combine date and time
      final timeParts = time.split(':');
      final scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      final response = await SupabaseService.client
          .from('appointments')
          .select()
          .eq('barber_shop_id', shopId)
          .eq('appointmentdate', scheduledAt.toIso8601String())
          .neq('status', 'cancelled');

      return (response as List).isEmpty;
    } catch (e) {
      developer.log('Error checking time slot: $e');
      return true; // Default to available in case of error, or handle otherwise
    }
  }

  Future<bool> createBooking({
    required String shopId,
    required List<service_model.Service> services,
    required DateTime date,
    required String time,
    String? barberId,
    String? barberName,
  }) async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return false;

    try {
      final timeParts = time.split(':');
      final scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      final serviceId = services.isNotEmpty ? services.first.id : null;

      final totalPrice = services.fold(
        0.0,
        (sum, service) => sum + service.price,
      );

      final bookingData = {
        'barber_shop_id': shopId,
        'userid': user.id,
        'serviceid':
            serviceId, // This might fail if DB is UUID, so we need SQL fix
        'barber_id': barberId,
        'appointmentdate': scheduledAt.toIso8601String(),
        'status': 'pending',
        'price': totalPrice,
      };

      await SupabaseService.client.from('appointments').insert(bookingData);

      // Send notification to the shop owner
      await _sendNotificationToShop(
        shopId: shopId,
        title: 'حجز جديد',
        message:
            'لديك حجز جديد بتاريخ ${date.year}/${date.month}/${date.day} الساعة $time',
        type: 'new_booking',
      );

      return true;
    } catch (e) {
      developer.log('Error creating booking: $e');
      return false;
    }
  }

  Future<void> _sendNotificationToShop({
    required String shopId,
    required String title,
    required String message,
    required String type,
  }) async {
    try {
      // 1. Get the shop owner's user_id
      final shopResponse = await SupabaseService.client
          .from('barber_shops')
          .select('user_id')
          .eq('id', shopId)
          .single();

      final ownerId = shopResponse['user_id'];

      if (ownerId != null) {
        // 2. Insert notification
        await SupabaseService.client.from('notifications').insert({
          'userid': ownerId,
          'title': title,
          'message': message,
          'type': type,
        });

        // 3. Send External Push Notification
        await NotificationService.sendNotification(
          targetUserId: ownerId,
          title: title,
          body: message,
        );
      }
    } catch (e) {
      developer.log('Error sending notification: $e');
    }
  }

  Future<void> notifyClient({
    required String clientId,
    required String title,
    required String message,
    required String type,
  }) async {
    try {
      // 1. Insert Internal Database Notification
      await SupabaseService.client.from('notifications').insert({
        'userid': clientId,
        'title': title,
        'message': message,
        'type': type,
      });

      // 2. Send External Push Notification
      await NotificationService.sendNotification(
        targetUserId: clientId,
        title: title,
        body: message,
      );
    } catch (e) {
      developer.log('Error notifying client: $e');
    }
  }

  Future<bool> updateAppointmentStatus({
    required String appointmentId,
    required String clientId,
    required String status,
    required String shopName,
  }) async {
    try {
      await SupabaseService.client
          .from('appointments')
          .update({'status': status})
          .eq('id', appointmentId);

      // Notify the client
      String title = '';
      String message = '';

      if (status == 'confirmed') {
        title = 'تم قبول حجزك ✅';
        message = 'تم تأكيد موعدك في صالون $shopName. نحن في انتظارك!';
      } else if (status == 'cancelled') {
        title = 'نعتذر، تم إلغاء الحجز ❌';
        message = 'تم إلغاء موعدك في صالون $shopName. يمكنك حجز موعد آخر.';
      } else if (status == 'completed') {
        title = 'شكراً لزيارتك ✨';
        message = 'نتمنى أن تكون قد استمتعت بالخدمة في صالون $shopName.';
      }

      if (title.isNotEmpty) {
        await notifyClient(
          clientId: clientId,
          title: title,
          message: message,
          type: 'status_update',
        );
      }

      return true;
    } catch (e) {
      developer.log('Error updating appointment status: $e');
      return false;
    }
  }

  Future<void> fetchUserAppointments() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      // Reverting to simple select to avoid relationship errors
      final response = await SupabaseService.client
          .from('appointments')
          .select()
          .eq('userid', user.id)
          .order('appointmentdate', ascending: false);

      _userAppointments = (response as List)
          .map((json) => Appointment.fromMap(json))
          .toList();
      notifyListeners();
    } catch (e) {
      developer.log('Error fetching user appointments: $e');
    }
  }
}
