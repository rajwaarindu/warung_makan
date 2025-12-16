import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_history_model.dart';

class AdminHistoryController extends GetxController {
  final SupabaseClient _client = Supabase.instance.client;

  final orders = <AdminOrder>[].obs;
  final isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  final statuses = const [
    'pesanan diterima',
    'pesanan dimasak',
    'pesanan selesai',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final data = await _client
          .from('payment_history')
          .select()
          .order('paid_when', ascending: false);

      final list = (data as List<dynamic>)
          .map((e) => AdminOrder.fromRow(e as Map<String, dynamic>))
          .toList();

      orders.assignAll(list);
    } catch (_) {
      errorMessage.value = 'Gagal memuat data pesanan';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateStatus({
    required String uuid,
    required String status,
  }) async {
    try {
      await _client.from('payment_history').update({
        'status': status,
      }).eq('uuid', uuid);

      final idx = orders.indexWhere((o) => o.uuid == uuid);
      if (idx != -1) {
        orders[idx] = orders[idx].copyWith(status: status);
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
