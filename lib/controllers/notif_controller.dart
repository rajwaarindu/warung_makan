import 'dart:async';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/payment_history_model.dart';
import '../models/inbox_model.dart';
import '../../../services/push_notification_service.dart';

class NotifController extends GetxController {
  final SupabaseClient _client = Supabase.instance.client;

  final RxList<PaymentHistory> orders = <PaymentHistory>[].obs;

  // Inbox FCM (dibawah notif pesanan)
  final RxList<InboxNotification> fcmInbox = <InboxNotification>[].obs;
  StreamSubscription<InboxNotification>? _fcmSub;

  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxnString errorMessage = RxnString();

  RealtimeChannel? _channel;

  String? get _userId => _client.auth.currentUser?.id;

  @override
  void onInit() {
    super.onInit();

    // load snapshot inbox yang sudah masuk sebelum page/controller dibuat
    fcmInbox.assignAll(PushNotificationService.inboxSnapshot);

    // realtime update ketika FCM masuk
    _fcmSub = PushNotificationService.inboxStream.listen((item) {
      fcmInbox.removeWhere((e) => e.id == item.id);
      fcmInbox.insert(0, item);
    });

    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await fetchHistory(showLoading: true);
    _subscribeRealtime();
  }

  Future<void> fetchHistory({required bool showLoading}) async {
    final userId = _userId;
    if (userId == null) {
      orders.clear();
      errorMessage.value = 'Silakan login untuk melihat notifikasi.';
      return;
    }

    if (showLoading) isLoading.value = true;
    errorMessage.value = null;

    try {
      final data = await _client
          .from('payment_history')
          .select()
          .eq('user_id', userId)
          .order('paid_when', ascending: false);

      final list = (data as List)
          .map((e) => PaymentHistory.fromMap(e as Map<String, dynamic>))
          .toList();

      orders.assignAll(list);
    } catch (e) {
      errorMessage.value = 'Gagal memuat notifikasi: $e';
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> refresh() async {
    isRefreshing.value = true;
    await fetchHistory(showLoading: false);
    isRefreshing.value = false;
  }

  void _subscribeRealtime() {
    final userId = _userId;
    if (userId == null) return;

    _channel?.unsubscribe();
    _channel = _client.channel('notif:payment_history:$userId');

    _channel!
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'payment_history',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) async {
            await fetchHistory(showLoading: false);
          },
        )
        .subscribe();
  }

  @override
  void onClose() {
    _fcmSub?.cancel();
    _channel?.unsubscribe();
    super.onClose();
  }
}
