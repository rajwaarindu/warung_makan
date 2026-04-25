import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../lib/models/cart_model.dart';
import '../../lib/models/user_model.dart';
import '../../lib/pages/payment_page.dart';
import '../support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PaymentPage warns when cart is empty', (tester) async {
    final cart = CartModel();

    await tester.pumpWidget(
      Provider<CartModel>.value(
        value: cart,
        child: buildTestApp(
          const PaymentPage(
            showMap: false,
            initialAddressText: 'Jl. Merdeka 1',
            initialSelectedLatLng: LatLng(-6.2, 106.8),
            initialLocationSource: 'Manual',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Bayar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Keranjang kosong'), findsOneWidget);
    expect(find.text('Tidak ada makanan yang dipesan.'), findsOneWidget);
  });

  testWidgets('PaymentPage validates payment method before submitting', (
    tester,
  ) async {
    final cart = CartModel();
    cart.addToCart(buildFood(name: 'Rendang Daging', price: 'Rp 28.000'));

    await tester.pumpWidget(
      Provider<CartModel>.value(
        value: cart,
        child: buildTestApp(
          const PaymentPage(
            showMap: false,
            initialAddressText: 'Jl. Merdeka 1',
            initialSelectedLatLng: LatLng(-6.2, 106.8),
            initialLocationSource: 'Manual',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Bayar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Metode pembayaran'), findsOneWidget);
    expect(
      find.text('Silakan pilih metode pembayaran terlebih dahulu.'),
      findsOneWidget,
    );
  });

  testWidgets('PaymentPage saves history and clears the cart on success', (
    tester,
  ) async {
    final cart = CartModel();
    final food = buildFood(name: 'Ayam Pop', price: 'Rp 25.000');
    cart.addToCart(food);
    cart.addToCart(food);

    final paymentController = FakePaymentController();
    final profileController = FakeProfileController(
      user: UserModel(
        id: 'user-7',
        username: 'Sari',
        email: 'sari@example.com',
      ),
    );

    await tester.pumpWidget(
      Provider<CartModel>.value(
        value: cart,
        child: buildTestApp(
          PaymentPage(
            paymentController: paymentController,
            profileController: profileController,
            showMap: false,
            initialSelectedMethod: 'QRIS',
            initialAddressText: 'Jl. Sudirman 8',
            initialSelectedLatLng: const LatLng(-6.2, 106.8),
            initialLocationSource: 'Manual',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Bayar Sekarang'));
    await tester.pumpAndSettle();

    expect(paymentController.callCount, 1);
    expect(paymentController.lastSave, isNotNull);
    expect(paymentController.lastSave!['username'], 'Sari');
    expect(paymentController.lastSave!['orderedItems'], 'Ayam Pop, Ayam Pop');
    expect(paymentController.lastSave!['cost'], 50000);
    expect(paymentController.lastSave!['paymentMethod'], 'QRIS');
    expect(paymentController.lastSave!['address'], 'Jl. Sudirman 8');
    expect(cart.itemCount, 0);
    expect(find.text('Pembayaran Berhasil'), findsOneWidget);
  });
}
