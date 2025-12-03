import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentController {
  final SupabaseClient _client = Supabase.instance.client;

  Future<void> savePaymentHistory({
    required String username,
    required String email,
    required String orderedItems,
    required double cost,
    required String paymentMethod,
    required String address, // 👈 tambahan
  }) async {
    await _client.from('payment_history').insert({
      'username': username,
      'email': email,
      'food_ordered': orderedItems,
      'cost': cost,
      'payment_method': paymentMethod,
      'paid_when': DateTime.now().toIso8601String(),
      'Address': address, // 👈 simpan ke kolom "Address"
    });
  }
}
