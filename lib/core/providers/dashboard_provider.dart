import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/appointment.dart';
import '../models/daily_stats.dart';
import '../services/supabase_service.dart';
import 'dart:developer' as developer;

class DashboardProvider with ChangeNotifier {
  DailyStats? _dailyStats;
  List<Appointment> _upcomingAppointments = [];
  final List<Map<String, dynamic>> _recentActivities = [];
  bool _isLoading = false;

  DailyStats? get dailyStats => _dailyStats;
  List<Appointment> get upcomingAppointments => _upcomingAppointments;
  List<Map<String, dynamic>> get recentActivities => _recentActivities;
  bool get isLoading => _isLoading;

  // Realtime subscription
  dynamic _appointmentSubscription;

  Future<void> fetchDashboardData(String shopId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        _fetchDailyStats(shopId),
        _fetchUpcomingAppointments(shopId),
      ]);
    } catch (e) {
      developer.log('Error fetching dashboard data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchDailyStats(String shopId) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      final response = await SupabaseService.client
          .from('daily_stats')
          .select()
          .eq('barber_shop_id', shopId)
          .eq('stat_date', today)
          .maybeSingle();

      if (response != null) {
        _dailyStats = DailyStats.fromMap(response);
      }
    } catch (e) {
      developer.log('Error fetching daily stats: $e');
    }
  }

  Future<void> _fetchUpcomingAppointments(String shopId) async {
    try {
      final now = DateTime.now().toIso8601String();
      final response = await SupabaseService.client
          .from('appointments')
          .select()
          .eq('barber_shop_id', shopId)
          .eq('status', 'pending')
          .gte('appointmentdate', now)
          .order('appointmentdate', ascending: true)
          .limit(5);

      _upcomingAppointments = (response as List)
          .map((json) => Appointment.fromMap(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      developer.log('Error fetching upcoming appointments: $e');
    }
  }

  void subscribeToAppointments(String shopId) {
    _appointmentSubscription = SupabaseService.client
        .from('appointments')
        .stream(primaryKey: ['id'])
        .eq('barber_shop_id', shopId)
        .listen((List<Map<String, dynamic>> data) {
          // Update upcoming appointments from stream
          _upcomingAppointments =
              data
                  .map((json) => Appointment.fromMap(json))
                  .where(
                    (app) =>
                        app.status == 'pending' &&
                        app.scheduledAt.isAfter(DateTime.now()),
                  )
                  .toList()
                ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

          // Limit to top 5
          if (_upcomingAppointments.length > 5) {
            _upcomingAppointments = _upcomingAppointments.sublist(0, 5);
          }

          // Add to recent activities if it's a new or changed event
          // For now, we just refresh the UI
          notifyListeners();
        });

    // Also listen to specific table changes for activities
    SupabaseService.client
        .channel('public:appointments')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'appointments',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'barber_shop_id',
            value: shopId,
          ),
          callback: (payload) {
            _addActivityFromPayload(payload);
          },
        )
        .subscribe();
  }

  void _addActivityFromPayload(PostgresChangePayload payload) {
    String title = '';
    Color color = Colors.grey;
    String type = 'info';

    if (payload.eventType == PostgresChangeEvent.insert) {
      final data = payload.newRecord;
      title = 'حجز جديد: ${data['userid'] ?? 'عميل'}';
      color = const Color(0xFF4CAF50);
      type = 'new_booking';
    } else if (payload.eventType == PostgresChangeEvent.update) {
      final newData = payload.newRecord;
      if (newData['status'] == 'cancelled') {
        title = 'تم إلغاء موعد: ${newData['userid'] ?? 'عميل'}';
        color = const Color(0xFFF44336);
        type = 'cancelled';
      } else if (newData['status'] == 'completed') {
        title = 'تم إكمال موعد: ${newData['userid'] ?? 'عميل'}';
        color = const Color(0xFFFF9800);
        type = 'payment';
      }
    }

    if (title.isNotEmpty) {
      _recentActivities.insert(0, {
        'type': type,
        'title': title,
        'time': 'الآن',
        'color': color,
      });
      if (_recentActivities.length > 10) {
        _recentActivities.removeLast();
      }
      notifyListeners();
    }
  }

  // Performance Reports Data
  Map<String, dynamic>? _shopPerformance;
  Map<String, dynamic> _staffPerformanceStats = {};

  Map<String, dynamic>? get shopPerformance => _shopPerformance;
  Map<String, dynamic> get staffPerformanceStats => _staffPerformanceStats;

  Future<void> fetchPerformanceData(
    String shopId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      final start = startDate.toIso8601String();
      final end = endDate.toIso8601String();

      // Parallel fetch
      final results = await Future.wait([
        SupabaseService.client.rpc(
          'get_shop_performance',
          params: {
            'p_shop_id': shopId,
            'p_start_date': start,
            'p_end_date': end,
          },
        ),
        SupabaseService.client.rpc(
          'get_staff_performance',
          params: {
            'p_shop_id': shopId,
            'p_start_date': start,
            'p_end_date': end,
          },
        ),
      ]);

      // Parse Shop Performance
      final shopData = results[0] as List;
      if (shopData.isNotEmpty) {
        _shopPerformance = shopData[0] as Map<String, dynamic>;
      } else {
        _shopPerformance = {
          'total_revenue': 0,
          'total_appointments': 0,
          'avg_rating': 0,
        };
      }

      // Parse Staff Performance (Convert list to Map for easier lookup by ID)
      final staffDataList = results[1] as List;
      final Map<String, dynamic> staffMap = {};
      for (var item in staffDataList) {
        if (item['barber_id'] != null) {
          staffMap[item['barber_id'].toString()] = item;
        }
      }
      _staffPerformanceStats =
          staffMap; // We will use a Map now instead of List
    } catch (e) {
      developer.log('Error fetching performance data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void disposeSubscription() {
    _appointmentSubscription?.cancel();
  }
}
