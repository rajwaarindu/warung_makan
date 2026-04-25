import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../../lib/models/admin_model.dart';
import '../../lib/models/payment_history_model.dart';
import '../../lib/pages/admin_history_page.dart';
import '../../lib/pages/admin_menu_page.dart';
import '../../lib/pages/admin_page.dart';
import '../../lib/pages/notif_page.dart';
import '../support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AdminPage blocks non-admin access', (tester) async {
    final controller = FakeAdminController(admin: false);

    await tester.pumpWidget(buildTestApp(AdminPage(controller: controller)));

    expect(find.text('Anda tidak memiliki akses admin.'), findsOneWidget);
  });

  testWidgets('AdminPage switches between menu and order tabs', (tester) async {
    final menuController = FakeAdminController(admin: true);
    menuController.foods.add(
      AdminFood(
        id: '1',
        name: 'Rendang Daging',
        price: 'Rp 28.000',
        category: 'makanan',
        imageUrl: '',
      ),
    );
    final historyController = FakeAdminHistoryController();

    await tester.pumpWidget(
      buildTestApp(
        AdminPage(
          controller: menuController,
          menuController: menuController,
          historyController: historyController,
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Rendang Daging'), findsOneWidget);
    expect(find.text('Kelola Menu'), findsOneWidget);

    await tester.tap(find.text('Kelola Pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada pesanan'), findsOneWidget);
  });

  testWidgets('AdminMenuPage validates fields and saves a new menu item', (
    tester,
  ) async {
    final controller = FakeAdminController(admin: true);

    await tester.pumpWidget(
      buildTestApp(Scaffold(body: AdminMenuPage(controller: controller))),
    );

    await tester.pumpAndSettle();

    expect(controller.fetchFoodsCallCount, 1);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan Menu'));
    await tester.pump();

    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Harga wajib diisi'), findsOneWidget);
    expect(find.text('Kategori wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Sate Ayam');
    await tester.enterText(find.byType(TextFormField).at(1), '28000');
    await tester.enterText(find.byType(TextFormField).at(2), 'makanan');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'Menu panggang favorit',
    );

    await tester.tap(find.text('Simpan Menu'));
    await tester.pumpAndSettle();

    expect(controller.createFoodCallCount, 1);
    expect(controller.lastCreateFood?['name'], 'Sate Ayam');
    expect(controller.lastCreateFood?['price'], '28000');
    expect(find.text('Menu berhasil ditambahkan'), findsOneWidget);
  });

  testWidgets('AdminHistoryPage updates order status in place', (tester) async {
    final controller = FakeAdminHistoryController();
    final order = buildAdminOrder(
      uuid: 'order-1',
      status: 'pesanan diterima',
      foodOrdered: 'Rendang Daging, Es Teh',
      paymentMethod: 'QRIS',
      cost: 53000,
    );
    controller.orders.add(order);

    await tester.pumpWidget(
      buildTestApp(Scaffold(body: AdminHistoryPage(controller: controller))),
    );

    await tester.pumpAndSettle();

    expect(find.text('Rendang Daging, Es Teh'), findsOneWidget);
    expect(
      find.text(
        NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        ).format(53000),
      ),
      findsOneWidget,
    );
    expect(controller.orders.first.status, 'pesanan diterima');

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('pesanan selesai').last);
    await tester.pumpAndSettle();

    expect(controller.updateStatusCallCount, 1);
    expect(controller.lastStatusValue, 'pesanan selesai');
    expect(controller.orders.first.status, 'pesanan selesai');
    expect(find.text('pesanan selesai'), findsWidgets);
  });

  testWidgets('AdminHistoryPage shows an error state when loading fails', (
    tester,
  ) async {
    final controller = FakeAdminHistoryController();
    controller.errorMessage.value = 'Gagal memuat data pesanan';

    await tester.pumpWidget(
      buildTestApp(Scaffold(body: AdminHistoryPage(controller: controller))),
    );

    await tester.pump();

    expect(find.text('Gagal memuat data pesanan'), findsOneWidget);
  });

  testWidgets('NotifPage updates visible status when the controller changes', (
    tester,
  ) async {
    final controller = FakeNotifController();
    controller.orders.add(
      PaymentHistory(
        uuid: 'history-1',
        username: 'Sari',
        email: 'sari@example.com',
        foodOrdered: 'Ayam Pop',
        cost: 25000,
        paymentMethod: 'QRIS',
        paidWhen: DateTime(2026, 4, 25, 10, 30),
        status: 'pesanan diterima',
        address: 'Jl. Sudirman 8',
        userId: 'user-2',
      ),
    );
    controller.fcmInbox.add(
      buildInboxNotification(
        id: 'fcm-1',
        title: 'Promo',
        body: 'Diskon untuk menu tertentu',
      ),
    );

    await tester.pumpWidget(buildTestApp(NotifPage(controller: controller)));

    await tester.pumpAndSettle();

    expect(find.text('Status: pesanan diterima'), findsWidgets);
    expect(find.text('Notifikasi lainnya'), findsOneWidget);

    controller.orders[0] = PaymentHistory(
      uuid: controller.orders[0].uuid,
      username: controller.orders[0].username,
      email: controller.orders[0].email,
      foodOrdered: controller.orders[0].foodOrdered,
      cost: controller.orders[0].cost,
      paymentMethod: controller.orders[0].paymentMethod,
      paidWhen: controller.orders[0].paidWhen,
      status: 'pesanan selesai',
      address: controller.orders[0].address,
      userId: controller.orders[0].userId,
    );
    await tester.pump();

    expect(find.text('Status: pesanan selesai'), findsWidgets);
  });
}
