import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:latlong2/latlong.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? password;
  final bool isVerified;
  final String role;
  final String? verificationCode;
  final String? avatarUrl;
  final String? location;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  LatLng? get latLng {
    if (location == null) return null;

    // Handle WKT format: POINT(long lat)
    if (location!.startsWith('POINT')) {
      try {
        final wkt = location!;
        final content = wkt.substring(wkt.indexOf('(') + 1, wkt.indexOf(')'));
        final parts = content.trim().split(RegExp(r'\s+'));
        final long = double.parse(parts[0]);
        final lat = double.parse(parts[1]);
        return LatLng(lat, long);
      } catch (_) {
        return null;
      }
    }

    // Handle string format: lat,long
    if (location!.contains(',')) {
      try {
        final parts = location!.split(',');
        return LatLng(double.parse(parts[0]), double.parse(parts[1]));
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.password,
    required this.isVerified,
    required this.role,
    this.verificationCode,
    this.avatarUrl,
    this.location,
    this.createdAt,
    this.updatedAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? password,
    bool? isVerified,
    String? role,
    String? verificationCode,
    String? avatarUrl,
    String? location,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      isVerified: isVerified ?? this.isVerified,
      role: role ?? this.role,
      verificationCode: verificationCode ?? this.verificationCode,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      location: location ?? this.location,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'is_verified': isVerified,
      'role': role,
      'verification_code': verificationCode,
      'avatar_url': avatarUrl,
      'location': location,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      isVerified: map['is_verified'] ?? false,
      role: map['role'] ?? '',
      verificationCode: map['verification_code'],
      avatarUrl: map['avatar_url'] ?? map['avatarUrl'],
      location: map['location'],
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'])
          : null,
    );
  }

  // إنشاء مستخدم من بيانات Supabase Auth
  factory User.fromSupabaseAuth(
    supabase.User authUser, {
    String role = 'user',
  }) {
    return User(
      id: authUser.id,
      name: authUser.userMetadata?['name'] ?? '',
      email: authUser.email ?? '',
      // Check metadata first, then fallback to authUser.phone, then empty string
      phone: authUser.userMetadata?['phone'] ?? authUser.phone ?? '',
      isVerified:
          authUser.emailConfirmedAt != null ||
          authUser.phoneConfirmedAt != null,
      role: role,
      avatarUrl: authUser.userMetadata?['avatar_url'],
      location: _parseLocation(authUser.userMetadata?['location']),
      createdAt: DateTime.parse(authUser.createdAt),
    );
  }

  static String? _parseLocation(dynamic locationData) {
    if (locationData == null) return null;
    if (locationData is String) return locationData;
    if (locationData is Map) {
      // Assuming GeoJSON format {type: Point, coordinates: [long, lat]}
      try {
        final coords = locationData['coordinates'] as List;
        return 'POINT(${coords[0]} ${coords[1]})';
      } catch (_) {
        return null; // or try parsing other formats
      }
    }
    return null;
  }

  // إنشاء مستخدم من بيانات قاعدة البيانات
  factory User.fromSupabaseData(Map<String, dynamic> data) {
    return User(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      isVerified: data['is_verified'] ?? false,
      role: data['role'] ?? 'user',
      verificationCode: data['verification_code'],
      avatarUrl: data['avatar_url'] ?? data['avatarUrl'],
      location: data['location'],
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : null,
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'])
          : null,
    );
  }
}
