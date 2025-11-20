import 'package:flutter/foundation.dart';
import 'food_model.dart';

class CartModel extends ChangeNotifier {
  final List<Food> _items = [];

  List<Food> get items => _items;

  void addToCart(Food food) {
    _items.add(food);
    notifyListeners();
  }

  void removeFromCart(Food food) {
    _items.remove(food);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // ✅ Tambahkan getter totalPrice agar bisa dipanggil di CartPage
  double get totalPrice {
    double total = 0;
    for (var item in _items) {
      // Ambil angka dari string "Rp 25.000" -> 25000
      final clean = item.price.replaceAll(RegExp(r'[^0-9]'), '');
      total += double.tryParse(clean) ?? 0;
    }
    return total;
  }

  // ✅ Tambahan opsional: menghitung jumlah item
  int get itemCount => _items.length;
}
