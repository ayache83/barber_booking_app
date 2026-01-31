import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:developer' as developer;

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  static SupabaseClient get client => Supabase.instance.client;

  // الحصول على client للاستخدام المباشر
  static SupabaseClient get supabase => client;

  // التحقق من حالة الاتصال
  static Future<bool> checkConnection() async {
    try {
      // محاولة تنفيذ استعلام بسيط للتحقق من الاتصال
      await client.from('users').select().limit(1);
      return true;
    } catch (e) {
      developer.log('Error connecting to Supabase: $e');
      return false;
    }
  }

  // الحصول على بيانات المستخدم الحالي
  static User? get currentUser => client.auth.currentUser;

  // التحقق من تسجيل الدخول
  static bool get isAuthenticated => currentUser != null;

  // تسجيل الخروج
  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  // إعادة تعيين كلمة المرور
  static Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }
}
