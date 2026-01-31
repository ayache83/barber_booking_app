import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'service.dart' as service_model;
import 'barber.dart';

class BarberShop {
  final String id;
  final String name;
  final String ownerName;
  final String email;
  final String? phone;
  final String? logoUrl;
  final String? commercialRegNumber;
  final List<service_model.Service> services;
  final List<String> galleryImages;
  final String? location;
  final String shopType; // 'men' or 'women'
  final Map<String, dynamic>? workingHours;
  final List<dynamic>? holidays;
  final String? privacyPolicy;
  final String subscriptionMode;
  final double subscriptionPrice;
  final double commissionRate;
  final DateTime? subscriptionExpiryDate;
  final bool isSubscriptionActive;
  final List<Barber> barbers;

  LatLng? get latLng {
    if (location == null) return null;

    // Handle WKT format: POINT(long lat)
    if (location!.startsWith('POINT')) {
      try {
        final content = location!.substring(
          location!.indexOf('(') + 1,
          location!.indexOf(')'),
        );
        final parts = content.trim().split(RegExp(r'\s+'));
        return LatLng(double.parse(parts[1]), double.parse(parts[0]));
      } catch (_) {}
    }

    // Handle string format: lat,long
    if (location!.contains(',')) {
      try {
        final parts = location!.split(',');
        return LatLng(double.parse(parts[0]), double.parse(parts[1]));
      } catch (_) {}
    }

    // Handle WKB Hex format (PostGIS default)
    // Example: 0101000020E610000074EC17F9C82023C02C257960CF633E40
    if (location!.length > 20 && !location!.startsWith('POINT')) {
      try {
        // Assume Little Endian (01) Point (01000020 for Point+SRID)
        // Skip Header: ByteOrder(1) + Type(4) + SRID(4) = 9 bytes = 18 chars
        const int startX = 18;
        const int length = 16; // 8 bytes per double * 2 chars

        if (location!.length >= startX + length * 2) {
          final hexX = location!.substring(startX, startX + length);
          final hexY = location!.substring(
            startX + length,
            startX + length + length,
          );

          double hexToDouble(String h) {
            List<int> bytes = [];
            for (var i = 0; i < h.length; i += 2) {
              bytes.add(int.parse(h.substring(i, i + 2), radix: 16));
            }
            return Uint8List.fromList(
              bytes,
            ).buffer.asByteData().getFloat64(0, Endian.little);
          }

          final lng = hexToDouble(hexX);
          final lat = hexToDouble(hexY);
          return LatLng(lat, lng);
        }
      } catch (_) {}
    }

    return null;
  }

  BarberShop({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.email,
    this.phone,
    this.logoUrl,
    this.commercialRegNumber,
    required this.services,
    required this.galleryImages,
    required this.shopType,
    this.location,
    this.workingHours,
    this.holidays,
    this.privacyPolicy,
    this.subscriptionMode = 'monthly',
    this.subscriptionPrice = 200.0,
    this.commissionRate = 10.0,
    this.subscriptionExpiryDate,
    this.isSubscriptionActive = true,
    this.barbers = const [],
  });

  BarberShop copyWith({
    String? id,
    String? name,
    String? ownerName,
    String? email,
    String? phone,
    String? logoUrl,
    String? commercialRegNumber,
    List<service_model.Service>? services,
    List<String>? galleryImages,
    String? location,
    String? shopType,
    Map<String, dynamic>? workingHours,
    List<dynamic>? holidays,
    String? privacyPolicy,
    String? subscriptionMode,
    double? subscriptionPrice,
    double? commissionRate,
    DateTime? subscriptionExpiryDate,
    bool? isSubscriptionActive,
    List<Barber>? barbers,
  }) {
    return BarberShop(
      id: id ?? this.id,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      logoUrl: logoUrl ?? this.logoUrl,
      commercialRegNumber: commercialRegNumber ?? this.commercialRegNumber,
      services: services ?? this.services,
      galleryImages: galleryImages ?? this.galleryImages,
      location: location ?? this.location,
      shopType: shopType ?? this.shopType,
      workingHours: workingHours ?? this.workingHours,
      holidays: holidays ?? this.holidays,
      privacyPolicy: privacyPolicy ?? this.privacyPolicy,
      subscriptionMode: subscriptionMode ?? this.subscriptionMode,
      subscriptionPrice: subscriptionPrice ?? this.subscriptionPrice,
      commissionRate: commissionRate ?? this.commissionRate,
      subscriptionExpiryDate:
          subscriptionExpiryDate ?? this.subscriptionExpiryDate,
      isSubscriptionActive: isSubscriptionActive ?? this.isSubscriptionActive,
      barbers: barbers ?? this.barbers,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'owner_name': ownerName,
      'email': email,
      'phone': phone,
      'logo_url': logoUrl,
      'commercial_reg_number': commercialRegNumber,
      'services': services.map((service) => service.toMap()).toList(),
      'gallery_images': galleryImages,
      'location': location,
      'shop_type': shopType,
      'working_hours': workingHours,
      'holidays': holidays,
      'privacy_policy': privacyPolicy,
      'subscription_mode': subscriptionMode,
      'subscription_price': subscriptionPrice,
      'commission_rate': commissionRate,
      'subscription_expiry_date': subscriptionExpiryDate?.toIso8601String(),
      'is_subscription_active': isSubscriptionActive,
      'barbers': barbers.map((barber) => barber.toMap()).toList(),
    };
  }

  factory BarberShop.fromMap(Map<String, dynamic> map) {
    // Handle location if it comes as GeoJSON map
    String? locationFn;
    if (map['location'] is Map) {
      try {
        final coords = map['location']['coordinates'] as List;
        // GeoJSON is [long, lat], we want "lat,long"
        locationFn = '${coords[1]},${coords[0]}';
      } catch (e) {
        locationFn = null;
      }
    } else if (map['location_wkt'] != null) {
      // Pass the raw string (WKT or Hex) to the model, latLng getter handles parsing
      locationFn = map['location_wkt'] as String;
    } else if (map['location'] is String &&
        (map['location'] as String).startsWith('POINT')) {
      // Handle WKT format: POINT(long lat)
      try {
        final wkt = map['location'] as String;
        final content = wkt.substring(wkt.indexOf('(') + 1, wkt.indexOf(')'));
        final parts = content.trim().split(RegExp(r'\s+'));
        final long = parts[0];
        final lat = parts[1];
        locationFn = '$lat,$long';
      } catch (e) {
        locationFn = null;
      }
    } else {
      locationFn = map['location'] as String?;
    }

    return BarberShop(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      ownerName: map['owner_name'] ?? map['ownerName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      logoUrl: map['logo_url'] ?? map['logoUrl'],
      commercialRegNumber:
          map['commercial_reg_number'] ?? map['commercialRegNumber'],
      services: List<service_model.Service>.from(
        map['services']?.map(
              (service) => service_model.Service.fromMap(service),
            ) ??
            [],
      ),
      galleryImages: List<String>.from(
        map['gallery_images'] ?? map['galleryImages'] ?? [],
      ),
      location: locationFn,
      shopType: map['shop_type'] ?? map['shopType'] ?? 'men',
      workingHours: map['working_hours'] ?? map['workingHours'],
      holidays: map['holidays'],
      privacyPolicy: map['privacy_policy'] ?? map['privacyPolicy'],
      subscriptionMode:
          map['subscription_mode'] ?? map['subscriptionMode'] ?? 'monthly',
      subscriptionPrice:
          (map['subscription_price'] ?? map['subscriptionPrice'] ?? 200.0)
              .toDouble(),
      commissionRate: (map['commission_rate'] ?? map['commissionRate'] ?? 10.0)
          .toDouble(),
      subscriptionExpiryDate: map['subscription_expiry_date'] != null
          ? DateTime.parse(map['subscription_expiry_date'])
          : null,
      isSubscriptionActive:
          map['is_subscription_active'] ?? map['isSubscriptionActive'] ?? true,
      barbers: List<Barber>.from(
        map['barbers']?.map((b) => Barber.fromMap(b)) ?? [],
      ),
    );
  }

  @override
  String toString() {
    return 'BarberShop(id: $id, name: $name, ownerName: $ownerName, email: $email, phone: $phone, logoUrl: $logoUrl, commercialRegNumber: $commercialRegNumber, services: $services, galleryImages: $galleryImages, location: $location, privacyPolicy: $privacyPolicy)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BarberShop &&
        other.id == id &&
        other.name == name &&
        other.ownerName == ownerName &&
        other.email == email &&
        other.phone == phone &&
        other.logoUrl == logoUrl &&
        other.commercialRegNumber == commercialRegNumber &&
        listEquals(other.services, services) &&
        listEquals(other.galleryImages, galleryImages) &&
        other.location == location &&
        other.privacyPolicy == privacyPolicy;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        ownerName.hashCode ^
        email.hashCode ^
        phone.hashCode ^
        logoUrl.hashCode ^
        commercialRegNumber.hashCode ^
        services.hashCode ^
        galleryImages.hashCode ^
        location.hashCode ^
        privacyPolicy.hashCode;
  }
}
