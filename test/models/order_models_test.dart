import 'package:flutter_test/flutter_test.dart';

import '../../lib/models/admin_history_model.dart';
import '../../lib/models/payment_history_model.dart';

void main() {
  group('AdminOrder', () {
    test('maps row data and preserves status updates', () {
      final order = AdminOrder.fromRow(<String, dynamic>{
        'uuid': 'order-1',
        'user_id': 'user-9',
        'username': 'Budi',
        'email': 'budi@example.com',
        'food_ordered': 'Rendang Daging',
        'cost': 28000,
        'payment_method': 'QRIS',
        'paid_when': '2026-04-25T10:15:00.000Z',
        'Address': 'Jl. Merdeka 1',
        'status': 'pesanan dimasak',
      });

      expect(order.uuid, 'order-1');
      expect(order.userId, 'user-9');
      expect(order.username, 'Budi');
      expect(order.email, 'budi@example.com');
      expect(order.foodOrdered, 'Rendang Daging');
      expect(order.cost, 28000);
      expect(order.paymentMethod, 'QRIS');
      expect(order.status, 'pesanan dimasak');
      expect(order.address, 'Jl. Merdeka 1');
      expect(
        order.copyWith(status: 'pesanan selesai').status,
        'pesanan selesai',
      );
    });
  });

  group('PaymentHistory', () {
    test('parses payment history rows for notifications and admin screens', () {
      final history = PaymentHistory.fromMap(<String, dynamic>{
        'uuid': 'history-1',
        'username': 'Sari',
        'email': 'sari@example.com',
        'food_ordered': 'Ayam Pop',
        'cost': '25000',
        'payment_method': 'Tunai di Tempat',
        'paid_when': DateTime.parse('2026-04-25T10:20:00.000Z'),
        'Address': 'Jl. Sudirman 8',
        'user_id': 'user-2',
        'status': 'pesanan diterima',
      });

      expect(history.uuid, 'history-1');
      expect(history.username, 'Sari');
      expect(history.email, 'sari@example.com');
      expect(history.foodOrdered, 'Ayam Pop');
      expect(history.cost, 25000);
      expect(history.paymentMethod, 'Tunai di Tempat');
      expect(history.address, 'Jl. Sudirman 8');
      expect(history.userId, 'user-2');
      expect(history.status, 'pesanan diterima');
    });
  });
}
