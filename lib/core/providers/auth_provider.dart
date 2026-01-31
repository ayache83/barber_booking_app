import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:latlong2/latlong.dart';
import '../models/user.dart' as app_user;
import '../services/supabase_service.dart';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';

class AuthProvider with ChangeNotifier {
  app_user.User? _currentUser;
  String? _verificationMethod; // 'email' or 'phone'
  bool _isVerified = false;
  String? _shopLogoUrl; // Store shop logo URL
  String? _shopName; // Store shop name
  String? _shopAddress; // Store shop address
  LatLng? _shopLocation; // Store shop location
  String? _shopType; // Store shop type (men/women)
  bool _isInitialAuthChecked = false;

  // Constructor to debug the state
  AuthProvider() {
    developer.log('AuthProvider initialized');
    _initializeUser();
  }

  app_user.User? get currentUser => _currentUser;
  String? get verificationMethod => _verificationMethod;
  bool get isVerified => _isVerified;
  String? get shopLogoUrl => _shopLogoUrl;
  String? get shopName => _shopName;
  String? get shopAddress => _shopAddress;
  LatLng? get shopLocation => _shopLocation;
  String? get shopType => _shopType;
  bool get isInitialAuthChecked => _isInitialAuthChecked;

  // Initialize user from current Supabase session
  Future<void> _initializeUser() async {
    try {
      final session = SupabaseService.client.auth.currentSession;
      if (session != null) {
        await fetchCurrentUser();
      }
    } finally {
      _isInitialAuthChecked = true;
      notifyListeners();
    }
  }

  void setUser(app_user.User user) {
    _currentUser = user;
    notifyListeners();
  }

  void setVerificationMethod(String method) {
    _verificationMethod = method;
    notifyListeners();
  }

  void setShopLogoUrl(String? logoUrl) {
    _shopLogoUrl = logoUrl;
    notifyListeners();
  }

  void setShopName(String? shopName) {
    _shopName = shopName;
    notifyListeners();
  }

  void setShopAddress(String? shopAddress) {
    _shopAddress = shopAddress;
    notifyListeners();
  }

  void setShopLocation(LatLng? shopLocation) {
    _shopLocation = shopLocation;
    notifyListeners();
  }

  void setShopType(String? shopType) {
    _shopType = shopType;
    notifyListeners();
  }

  void verifyUser() {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(isVerified: true);
      _isVerified = true;
      notifyListeners();
    }
  }

  // Save verification status to persistent storage
  Future<void> saveVerificationStatus() async {
    // In Supabase, verification status is managed by the auth service
    // We can just reload the user to get the latest status
    await fetchCurrentUser();
  }

  void updateUserDataAfterLogin() {
    // No longer needed to sync with local list, just fetch from Supabase
    fetchCurrentUser();
  }

  // Verify OTP for Phone or Email
  Future<bool> verifyOTP(String token, String type) async {
    try {
      final response = await SupabaseService.client.auth.verifyOTP(
        token: token,
        type: type == 'email' ? supabase.OtpType.signup : supabase.OtpType.sms,
        phone: type == 'phone' ? _currentUser?.phone : null,
        email: type == 'email' ? _currentUser?.email : null,
      );

      if (response.user != null) {
        _isVerified = true;
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(isVerified: true);
        }
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      developer.log('Error verifying OTP: $e');
      return false;
    }
  }

  // Legacy verify account (kept for compatibility with existing calls, but updated to use OTP or reload)
  Future<bool> verifyAccount(String verificationCode) async {
    // If we are using Email, usually we just check if email is confirmed.
    // If Phone, we verify OTP.

    developer.log('Verifying account with code: $verificationCode');
    developer.log('Current user before verification: ${_currentUser?.email}');
    if (_verificationMethod == 'phone' ||
        (_currentUser?.phone != null && _currentUser!.phone.isNotEmpty)) {
      return await verifyOTP(verificationCode, 'phone');
    } else if (_verificationMethod == 'email') {
      // For email signup, if using OTP setting in Supabase:
      return await verifyOTP(verificationCode, 'email');
      // If using magic link, this method might not be relevant in the same way,
      // but the UI asks for a code, so we assume OTP or we might need to handle link clicks.
    }

    return false;
  }

  Future<void> resendVerificationCode() async {
    try {
      if (_currentUser?.email != null) {
        await SupabaseService.client.auth.resend(
          type: supabase.OtpType.signup,
          email: _currentUser!.email,
        );
      } else if (_currentUser?.phone != null) {
        await SupabaseService.client.auth.resend(
          type: supabase.OtpType.sms,
          phone: _currentUser!.phone,
        );
      }
    } catch (e) {
      developer.log('Error resending code: $e');
      rethrow;
    }
  }

  Future<bool> registerBarber({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String verificationMethod,
    String? shopName,
    String? shopType,
    String? logoPath, // Changed parameter name to be more descriptive
  }) async {
    try {
      _verificationMethod = verificationMethod;

      // Register with Supabase
      final authResponse = await SupabaseService.client.auth.signUp(
        email: verificationMethod == 'email' && email.isNotEmpty ? email : null,
        phone: verificationMethod == 'phone' && phone.isNotEmpty ? phone : null,
        password: password,
        data: {
          'name': name,
          'phone': phone, // Keep phone in metadata for reference
          'role': 'barber',
          'shop_name': shopName,
          'shop_type': shopType,
          // Don't pass logoUrl to metadata here, we'll handle it after signup
        },
      );

      if (authResponse.user != null) {
        // Create user object
        final user = app_user.User.fromSupabaseAuth(
          authResponse.user!,
          role: 'barber',
        );
        _currentUser = user;

        // If Supabase auto-confirmed the user (e.g. Confirm Email is OFF)
        if (authResponse.user!.emailConfirmedAt != null ||
            authResponse.user!.phoneConfirmedAt != null) {
          _isVerified = true;
        }

        // --- Handle Logo Upload AFTER Signup ---
        // At this point, authResponse.user is available, so session is established (if not needing email confirm)
        // or at least we have the user id for public buckets.
        if (logoPath != null &&
            logoPath.isNotEmpty &&
            !logoPath.startsWith('http')) {
          try {
            final fileName =
                'logo_${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
            final storagePath = '${user.id}/$fileName';

            // Handle file upload for different platforms
            final fileBytes = await _getFileBytes(logoPath);
            if (fileBytes != null) {
              await SupabaseService.client.storage
                  .from('barber-images')
                  .uploadBinary(storagePath, fileBytes);

              final finalLogoUrl = SupabaseService.client.storage
                  .from('barber-images')
                  .getPublicUrl(storagePath);

              // Update the shop record created by the trigger
              await SupabaseService.client
                  .from('barber_shops')
                  .update({'logo_url': finalLogoUrl})
                  .eq('user_id', user.id);

              _shopLogoUrl = finalLogoUrl;
              developer.log('Logo uploaded and shop updated: $finalLogoUrl');
            }
          } catch (e) {
            developer.log('Error uploading logo in registerBarber: $e');
            // Continue registration even if logo upload fails
          }
        }

        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      developer.log('Error registering barber: $e');
      rethrow; // Rethrow to let the UI handle the specific error (like Rate Limit)
    }
  }

  Future<bool> registerClient({
    required String name,
    required String? email,
    required String phone,
    required String password,
    required String gender,
    required String verificationMethod,
    required LatLng location,
    String? profileImagePath,
  }) async {
    try {
      _verificationMethod = verificationMethod;

      final String? authEmail =
          (verificationMethod == 'email' && email != null && email.isNotEmpty)
          ? email
          : null;
      final String? authPhone =
          (verificationMethod == 'phone' && phone.isNotEmpty) ? phone : null;

      // Register with Supabase Auth
      final authResponse = await SupabaseService.client.auth.signUp(
        email: authEmail,
        phone: authPhone,
        password: password,
        data: {'name': name, 'role': 'client', 'gender': gender},
      );

      if (authResponse.user != null) {
        final userId = authResponse.user!.id;

        // Handle Avatar Upload
        String? avatarUrl;
        if (profileImagePath != null && !kIsWeb) {
          try {
            final fileName =
                'avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
            final storagePath = 'avatars/$fileName';

            final fileBytes = await _getFileBytes(profileImagePath);
            if (fileBytes != null) {
              await SupabaseService.client.storage
                  .from('barber-images')
                  .uploadBinary(storagePath, fileBytes);

              avatarUrl = SupabaseService.client.storage
                  .from('barber-images')
                  .getPublicUrl(storagePath);
            }
          } catch (e) {
            developer.log('Error uploading client avatar: $e');
          }
        }

        // Create Profile record
        // We do this explicitly because the auth trigger might not handle all custom fields (gender, location)
        await SupabaseService.client.from('profiles').upsert({
          'id': userId,
          'name': name,
          'email': email,
          'phone': phone,
          'gender': gender,
          'avatar_url': avatarUrl,
          'role': 'user',
          'location': 'POINT(${location.longitude} ${location.latitude})',
        });

        _currentUser = app_user.User.fromSupabaseAuth(
          authResponse.user!,
          role: 'client',
        ).copyWith(name: name, phone: phone, avatarUrl: avatarUrl);

        if (authResponse.user!.emailConfirmedAt != null ||
            authResponse.user!.phoneConfirmedAt != null) {
          _isVerified = true;
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      developer.log('Error registering client: $e');
      rethrow;
    }
  }

  // Helper method to handle file bytes extraction for different platforms
  Future<Uint8List?> _getFileBytes(String filePath) async {
    try {
      // Check if we're on web platform
      if (kIsWeb) {
        // On web, we need to handle file differently
        // For now, we'll skip logo upload on web as it requires different handling
        developer.log('Logo upload skipped on web platform');
        return null;
      } else {
        // On mobile platforms, use File as before
        final file = File(filePath);
        final bytes = await file.readAsBytes();
        return Uint8List.fromList(bytes);
      }
    } catch (e) {
      developer.log('Error reading file bytes: $e');
      return null;
    }
  }

  Future<bool> loginBarber({
    required String emailOrPhone,
    required String password,
  }) async {
    return await loginWithSupabase(
      emailOrPhone: emailOrPhone,
      password: password,
    );
  }

  // تسجيل مستخدم جديد باستخدام Supabase
  Future<bool> registerUserWithSupabase({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? shopName,
  }) async {
    // Reusing logic from registerBarber for now, or keep this for client app
    try {
      final response = await SupabaseService.client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'phone': phone, 'role': 'user'},
      );

      if (response.user != null) {
        final user = app_user.User.fromSupabaseAuth(
          response.user!,
          role: 'user',
        );
        _currentUser = user;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      developer.log('Error registering user: $e');
      return false;
    }
  }

  // تسجيل الدخول باستخدام Supabase
  Future<bool> loginWithSupabase({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      developer.log('ST-LOGIN: Starting login for $emailOrPhone');
      final isEmail = emailOrPhone.contains('@');

      supabase.AuthResponse response;
      try {
        if (isEmail) {
          response = await SupabaseService.client.auth.signInWithPassword(
            email: emailOrPhone,
            password: password,
          );
        } else {
          response = await SupabaseService.client.auth.signInWithPassword(
            phone: emailOrPhone,
            password: password,
          );
        }
        developer.log('ST-LOGIN: Auth successful for ${response.user?.id}');
      } catch (e) {
        developer.log('ST-LOGIN: Auth failed: $e');
        rethrow;
      }

      if (response.user != null) {
        final user = app_user.User.fromSupabaseAuth(
          response.user!,
          role: response.user!.userMetadata?['role'] ?? 'user',
        );
        _currentUser = user;

        // Fetch profile data
        try {
          developer.log('ST-LOGIN: Fetching profile for ${user.id}');
          final profileData = await SupabaseService.client
              .from('profiles')
              .select()
              .eq('id', user.id)
              .maybeSingle();

          if (profileData != null) {
            developer.log('ST-LOGIN: Profile fetched successfully');
            _currentUser = user.copyWith(
              phone: profileData['phone'] ?? user.phone,
              role: profileData['role'] ?? user.role,
              isVerified: true,
            );
          } else {
            developer.log('ST-LOGIN: No profile found in database');
          }
        } catch (e) {
          developer.log('ST-LOGIN: Profile fetch failed: $e');
          // We don't rethrow here to allow login even if profile fetch fails
        }

        _isVerified = true;
        notifyListeners();
        return true;
      } else {
        developer.log('ST-LOGIN: Response user is null');
        return false;
      }
    } catch (e) {
      developer.log('ST-LOGIN: LOGIN_ERROR: $e');
      rethrow;
    }
  }

  // التحقق من البريد الإلكتروني باستخدام Supabase
  Future<bool> verifyEmailWithSupabase() async {
    try {
      // Reload user
      final response = await SupabaseService.client.auth.getUser();
      if (response.user != null) {
        // check email_confirmed_at
        if (response.user!.emailConfirmedAt != null) {
          _isVerified = true;
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      developer.log('Error verifying email with Supabase: $e');
      return false;
    }
  }

  // تسجيل الخروج باستخدام Supabase
  Future<void> logoutWithSupabase() async {
    try {
      await SupabaseService.client.auth.signOut();
      _currentUser = null;
      _isVerified = false;
      notifyListeners();
    } catch (e) {
      developer.log('Error logging out with Supabase: $e');
    }
  }

  // جلب بيانات المستخدم الحالي
  Future<void> fetchCurrentUser() async {
    try {
      // Check if there is even a session before fetching
      if (SupabaseService.client.auth.currentSession == null) {
        developer.log('No active session found, skipping fetchCurrentUser');
        return;
      }

      final response = await SupabaseService.client.auth.getUser();

      if (response.user != null) {
        final user = app_user.User.fromSupabaseAuth(response.user!);
        _currentUser = user;
        // Check if email verified
        if (response.user!.emailConfirmedAt != null ||
            response.user!.phoneConfirmedAt != null) {
          _isVerified = true;
        }
        notifyListeners();
      }
    } catch (e) {
      developer.log('Error fetching current user: $e');
    }
  }

  // تحديث بيانات المستخدم
  Future<bool> updateUserProfile({
    String? name,
    String? phone,
    String? shopName,
    String? avatarUrl,
    String? location,
  }) async {
    try {
      if (_currentUser == null) return false;

      final userId = SupabaseService.client.auth.currentUser?.id;
      if (userId == null) return false;

      final updates = <String, dynamic>{};

      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (shopName != null) updates['shop_name'] = shopName;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
      if (location != null) {
        if (location.contains(',')) {
          // Convert lat,long to WKT
          try {
            final parts = location.split(',');
            final lat = parts[0];
            final long = parts[1];
            updates['location'] = 'POINT($long $lat)';
          } catch (_) {
            updates['location'] = location;
          }
        } else {
          updates['location'] = location;
        }
      }

      // Update in profiles table
      await SupabaseService.client
          .from('profiles')
          .update({...updates, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', userId);

      // Local update
      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        phone: phone ?? _currentUser!.phone,
        avatarUrl: avatarUrl ?? _currentUser!.avatarUrl,
        location: location ?? _currentUser!.location,
      );

      notifyListeners();
      return true;
    } catch (e) {
      developer.log('Error updating user profile: $e');
      return false;
    }
  }

  Future<String?> uploadAvatar(String fileName, Uint8List bytes) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final storagePath = '$userId/$fileName';
      await SupabaseService.client.storage
          .from('barber-images') // Reusing the same bucket for simplicity
          .uploadBinary(storagePath, bytes);

      final imageUrl = SupabaseService.client.storage
          .from('barber-images')
          .getPublicUrl(storagePath);

      return imageUrl;
    } catch (e) {
      developer.log('Error uploading avatar: $e');
      return null;
    }
  }
}
