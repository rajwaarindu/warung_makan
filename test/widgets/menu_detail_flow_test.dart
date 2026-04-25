import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../lib/models/cart_model.dart';
import '../../lib/pages/detail_page.dart';
import '../../lib/widgets/food_card.dart';
import '../support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('FoodCard renders menu data and opens detail page', (
    tester,
  ) async {
    final cart = CartModel();
    final food = buildFood(name: 'Rendang Daging', price: 'Rp 28.000');
    final observer = TestNavigatorObserver();

    await tester.pumpWidget(
      Provider<CartModel>.value(
        value: cart,
        child: buildTestApp(
          Scaffold(
            body: SizedBox(
              width: 220,
              height: 280,
              child: FoodCard(food: food),
            ),
          ),
          observers: [observer],
        ),
      ),
    );

    expect(find.text('Rendang Daging'), findsOneWidget);
    expect(find.text('Rp 28.000'), findsOneWidget);

    await tester.tap(find.byType(InkWell));
    await tester.pumpAndSettle();

    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.text('Tambah ke Keranjang'), findsOneWidget);

    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pump();

    expect(cart.itemCount, 1);
    expect(cart.items.single.name, 'Rendang Daging');
    expect(find.text('Ditambahkan ke keranjang!'), findsOneWidget);
    expect(observer.pushedRoutes, isNotEmpty);
  });

  testWidgets('DetailPage adds selected menu item to the cart', (tester) async {
    final cart = CartModel();
    final food = buildFood(
      name: 'Ayam Pop',
      price: 'Rp 25.000',
      description: 'Ayam goreng khas Padang',
    );

    await tester.pumpWidget(
      Provider<CartModel>.value(
        value: cart,
        child: buildTestApp(DetailPage(food: food)),
      ),
    );

    expect(find.text('Ayam Pop'), findsWidgets);
    expect(find.text('Rp 25.000'), findsOneWidget);
    expect(find.text('Ayam goreng khas Padang'), findsOneWidget);

    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pump();

    expect(cart.itemCount, 1);
    expect(cart.quantityOf(food), 1);
    expect(find.text('Ditambahkan ke keranjang!'), findsOneWidget);
  });
}
