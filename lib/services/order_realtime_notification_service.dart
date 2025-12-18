import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'push_notification_service.dart';

class OrderRealtimeNotificationService {
  OrderRealtimeNotificationService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static RealtimeChannel? _channel;
  static StreamSubscription<AuthState>? _authSub;

  static Future<void> init() async {
    _bindAuth();
    final userId = _client.auth.currentUser?.id;
    if (userId != null) {
      _subscribe(userId);
    }
  }

  static void _bindAuth() {
    _authSub?.cancel();
    _authSub = _client.auth.onAuthStateChange.listen((state) {
      final userId = state.session?.user.id;
      if (userId == null) {
        _channel?.unsubscribe();
        _channel = null;
        return;
      }
      _subscribe(userId);
    });
  }

  static void _subscribe(String userId) {
    _channel?.unsubscribe();

    _channel = _client.channel('notif:payment_history:$userId');

    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'payment_history',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) async {
            final rec = payload.newRecord;
            if (rec == null) return;

            final status = (rec['status'] ?? '').toString();
            final food = (rec['food_ordered'] ?? 'Pesanan').toString();

            await PushNotificationService.showLocal(
              title: 'Update pesanan',
              body: '$food • $status',
            );
          },
        )
        .subscribe();
  }

  static Future<void> dispose() async {
    await _authSub?.cancel();
    await _channel?.unsubscribe();
    _authSub = null;
    _channel = null;
  }
}
