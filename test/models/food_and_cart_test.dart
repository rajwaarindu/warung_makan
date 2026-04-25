import 'package:flutter_test/flutter_test.dart';

import '../../lib/models/cart_model.dart';
import '../../lib/models/food_model.dart';
import '../support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Food model', () {
    test('parses API and Supabase maps into Food objects', () {
      final apiFood = Food.fromJson(<String, dynamic>{
        'strMeal': 'Sate Ayam',
        'strMealThumb': 'https://example.com/sate.jpg',
        'strCategory': 'makanan',
        'strInstructions': 'Bakar hingga matang',
      });

      expect(apiFood.name, 'Sate Ayam');
      expect(apiFood.price, 'Rp 20.000');
      expect(apiFood.imageUrl, 'https://example.com/sate.jpg');
      expect(apiFood.category, 'makanan');
      expect(apiFood.description, 'Bakar hingga matang');

      final supabaseFood = Food.fromSupabase(<String, dynamic>{
        'name': 'Es Teh Manis',
        'price': 'Rp 8.000',
        'image_url': 'https://example.com/teh.jpg',
        'category': 'minuman',
        'description': 'Minuman dingin',
      });

      expect(supabaseFood.name, 'Es Teh Manis');
      expect(supabaseFood.price, 'Rp 8.000');
      expect(supabaseFood.imageUrl, 'https://example.com/teh.jpg');
      expect(supabaseFood.category, 'minuman');
      expect(supabaseFood.description, 'Minuman dingin');
    });

    test('returns offline fallback sample data', () {
      expect(Food.offlineFallback(), same(Food.sampleData.first));
      expect(Food.sampleData, isNotEmpty);
    });
  });

  group('CartModel', () {
    test('tracks quantities, totals, unique items, and most popular item', () {
      final cart = CartModel();
      final rendang = buildFood(name: 'Rendang Daging', price: 'Rp 28.000');
      final ayam = buildFood(name: 'Ayam Pop', price: 'Rp 25.000');

      cart.addToCart(rendang);
      cart.addToCart(rendang);
      cart.addToCart(ayam);

      expect(cart.itemCount, 3);
      expect(cart.quantityOf(rendang), 2);
      expect(cart.quantityOf(ayam), 1);
      expect(cart.uniqueItems, hasLength(2));
      expect(cart.totalPrice, 81000);
      expect(cart.mostPopularFood, same(rendang));

      cart.decreaseQuantity(rendang);
      expect(cart.quantityOf(rendang), 1);
      expect(cart.totalPrice, 53000);

      cart.removeFromCart(rendang);
      expect(cart.quantityOf(rendang), 0);
      expect(cart.uniqueItems, hasLength(1));

      cart.clearCart();
      expect(cart.itemCount, 0);
      expect(cart.totalPrice, 0);
      expect(cart.mostPopularFood, isNull);
    });

    test('parses prices with non-numeric characters safely', () {
      final cart = CartModel();
      cart.addToCart(buildFood(name: 'Soup', price: 'Rp 12.500'));
      cart.addToCart(buildFood(name: 'Tea', price: 'Rp 7.500'));

      expect(cart.totalPrice, 20000);
    });
  });
}
