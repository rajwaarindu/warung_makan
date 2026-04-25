import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../lib/models/cart_model.dart';
import '../../lib/pages/cart_page.dart';
import '../support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CartPage shows empty state when cart has no items', (
    tester,
  ) async {
    final cart = CartModel();

    await tester.pumpWidget(
      Provider<CartModel>.value(
        value: cart,
        child: buildTestApp(
          CartPage(popularFoodController: FakePopularFoodController(null)),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Keranjang masih kosong'), findsOneWidget);
    expect(cart.itemCount, 0);
  });

  testWidgets('CartPage updates quantities and shows popular recommendation', (
    tester,
  ) async {
    final cart = CartModel();
    final rendang = buildFood(name: 'Rendang Daging', price: 'Rp 28.000');
    final popular = buildFood(name: 'Ayam Pop', price: 'Rp 25.000');
    cart.addToCart(rendang);
    cart.addToCart(rendang);

    final popularController = FakePopularFoodController(popular);

    await tester.pumpWidget(
      Provider<CartModel>.value(
        value: cart,
        child: buildTestApp(CartPage(popularFoodController: popularController)),
      ),
    );

    await tester.pumpAndSettle();

    expect(popularController.callCount, 1);
    expect(find.text('Menu populer'), findsOneWidget);
    expect(find.text('Ayam Pop'), findsOneWidget);
    expect(find.text('Rp 56.000'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pump();

    expect(cart.quantityOf(rendang), 3);
    expect(find.text('Total: Rp 84000'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.remove_circle_outline));
    await tester.pump();

    expect(cart.quantityOf(rendang), 2);
    expect(find.text('Total: Rp 56000'), findsOneWidget);

    await tester.tap(find.text('Tambah'));
    await tester.pump();

    expect(cart.quantityOf(popular), 1);
    expect(cart.itemCount, 3);
  });
}
