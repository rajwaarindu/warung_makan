import 'package:flutter/foundation.dart';
import 'food_model.dart';

class CartModel extends ChangeNotifier {
  final List<Food> _items = [];

  List<Food> get items => _items;

  List<Food> get uniqueItems {
    final Map<String, Food> seen = {};
    for (final item in _items) {
      seen[item.name] = item;
    }
    return seen.values.toList();
  }

  void addToCart(Food food) {
    _items.add(food);
    notifyListeners();
  }

  void decreaseQuantity(Food food) {
    final index = _items.lastIndexWhere((f) => f.name == food.name);
    if (index != -1) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void removeFromCart(Food food) {
    _items.removeWhere((f) => f.name == food.name);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  double get totalPrice {
    double total = 0;
    for (var item in _items) {
      final clean = item.price.replaceAll(RegExp(r'[^0-9]'), '');
      total += double.tryParse(clean) ?? 0;
    }
    return total;
  }

  int quantityOf(Food food) {
    return _items.where((f) => f.name == food.name).length;
  }

  int get itemCount => _items.length;

  Food? get mostPopularFood {
    if (_items.isEmpty) {
      return null;
    }
    final Map<String, int> counts = {};
    Food? candidate;
    int best = 0;
    for (final item in _items) {
      final key = item.name;
      final count = (counts[key] ?? 0) + 1;
      counts[key] = count;
      if (count > best) {
        best = count;
        candidate = item;
      }
    }
    return candidate;
  }
}
