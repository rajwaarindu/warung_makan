import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../lib/controllers/admin_controller.dart';
import '../../lib/controllers/admin_history_controller.dart';
import '../../lib/controllers/notif_controller.dart';
import '../../lib/controllers/payment_controller.dart';
import '../../lib/controllers/popular_food_controller.dart';
import '../../lib/controllers/profile_controller.dart';
import '../../lib/models/admin_history_model.dart';
import '../../lib/models/admin_model.dart';
import '../../lib/models/cart_model.dart';
import '../../lib/models/food_model.dart';
import '../../lib/models/inbox_model.dart';
import '../../lib/models/user_model.dart';

bool _supabaseInitialized = false;

Future<void> initializeTestEnvironment() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});

  if (!_supabaseInitialized) {
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      anonKey: 'public-anon-key',
    );
    _supabaseInitialized = true;
  }
}

Widget buildTestApp(
  Widget child, {
  List<NavigatorObserver> observers = const [],
}) {
  return MaterialApp(home: child, navigatorObservers: observers);
}

Widget buildProviderApp(
  Widget child, {
  required CartModel cartModel,
  List<NavigatorObserver> observers = const [],
}) {
  return ChangeNotifierProvider<CartModel>.value(
    value: cartModel,
    child: buildTestApp(child, observers: observers),
  );
}

class TestNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushedRoutes = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRoutes.add(route);
    super.didPush(route, previousRoute);
  }
}

class FakePopularFoodController extends PopularFoodController {
  FakePopularFoodController(this.result);

  final Food? result;
  int callCount = 0;

  @override
  Future<Food?> fetchMostPopularFood() async {
    callCount++;
    return result;
  }
}

class FakePaymentController extends PaymentController {
  int callCount = 0;
  Map<String, Object?>? lastSave;
  bool throwOnSave = false;

  @override
  Future<void> savePaymentHistory({
    required String username,
    required String email,
    required String orderedItems,
    required double cost,
    required String paymentMethod,
    required String address,
  }) async {
    callCount++;
    lastSave = <String, Object?>{
      'username': username,
      'email': email,
      'orderedItems': orderedItems,
      'cost': cost,
      'paymentMethod': paymentMethod,
      'address': address,
    };

    if (throwOnSave) {
      throw Exception('save failed');
    }
  }
}

class FakeProfileController extends ProfileController {
  FakeProfileController({required this.user}) : super(Supabase.instance.client);

  final UserModel? user;

  @override
  Future<UserModel?> getCurrentUser() async => user;
}

class FakeAdminController extends AdminController {
  FakeAdminController({this.admin = true}) : super();

  final bool admin;
  int fetchFoodsCallCount = 0;
  int createFoodCallCount = 0;
  int updateFoodCallCount = 0;
  int deleteFoodCallCount = 0;
  Map<String, Object?>? lastCreateFood;
  Map<String, Object?>? lastUpdateFood;
  String? lastDeleteId;

  @override
  bool get isAdmin => admin;

  @override
  Future<void> fetchFoods() async {
    fetchFoodsCallCount++;
  }

  @override
  Future<String?> createFood({
    required String name,
    required String price,
    required String category,
    String? description,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    createFoodCallCount++;
    lastCreateFood = <String, Object?>{
      'name': name,
      'price': price,
      'category': category,
      'description': description,
      'hasImageBytes': imageBytes != null,
      'imageFileName': imageFileName,
    };

    foods.add(
      AdminFood(
        id: (foods.length + 1).toString(),
        name: name,
        price: price,
        category: category,
        description: description,
        imageUrl: '',
      ),
    );
    return null;
  }

  @override
  Future<String?> updateFood({
    required String id,
    required String name,
    required String price,
    required String category,
    String? description,
    Uint8List? newImageBytes,
    String? newImageFileName,
  }) async {
    updateFoodCallCount++;
    lastUpdateFood = <String, Object?>{
      'id': id,
      'name': name,
      'price': price,
      'category': category,
      'description': description,
      'hasImageBytes': newImageBytes != null,
      'newImageFileName': newImageFileName,
    };

    final index = foods.indexWhere((food) => food.id == id);
    if (index != -1) {
      foods[index] = AdminFood(
        id: id,
        name: name,
        price: price,
        category: category,
        description: description,
        imagePath: foods[index].imagePath,
        imageUrl: foods[index].imageUrl,
      );
    }
    return null;
  }

  @override
  Future<bool> deleteFood(String id) async {
    deleteFoodCallCount++;
    lastDeleteId = id;
    foods.removeWhere((food) => food.id == id);
    return true;
  }
}

class FakeAdminHistoryController extends AdminHistoryController {
  FakeAdminHistoryController({this.updateResult = true}) : super();

  final bool updateResult;
  int fetchOrdersCallCount = 0;
  int updateStatusCallCount = 0;
  String? lastStatusId;
  String? lastStatusValue;

  @override
  Future<void> fetchOrders() async {
    fetchOrdersCallCount++;
  }

  @override
  Future<bool> updateStatus({
    required String uuid,
    required String status,
  }) async {
    updateStatusCallCount++;
    lastStatusId = uuid;
    lastStatusValue = status;

    final index = orders.indexWhere((order) => order.uuid == uuid);
    if (index != -1) {
      orders[index] = orders[index].copyWith(status: status);
    }
    return updateResult;
  }
}

class FakeNotifController extends NotifController {
  FakeNotifController() : super();

  int refreshCallCount = 0;

  @override
  Future<void> refresh() async {
    refreshCallCount++;
  }
}

Food buildFood({
  required String name,
  String price = 'Rp 20.000',
  String imageUrl = 'https://example.com/food.jpg',
  String category = 'makanan',
  String? description,
}) {
  return Food(
    name: name,
    price: price,
    imageUrl: imageUrl,
    category: category,
    description: description,
  );
}

AdminOrder buildAdminOrder({
  required String uuid,
  required String status,
  String username = 'Andi',
  String email = 'andi@example.com',
  String foodOrdered = 'Rendang Daging',
  double cost = 28000,
  String paymentMethod = 'QRIS',
  DateTime? paidWhen,
  String? address = 'Jl. Merdeka 1',
}) {
  return AdminOrder(
    uuid: uuid,
    userId: 'user-1',
    username: username,
    email: email,
    foodOrdered: foodOrdered,
    cost: cost,
    paymentMethod: paymentMethod,
    paidWhen: paidWhen ?? DateTime(2026, 4, 25, 10, 15),
    address: address,
    status: status,
  );
}

InboxNotification buildInboxNotification({
  required String id,
  required String title,
  String body = '',
  DateTime? receivedAt,
}) {
  return InboxNotification(
    id: id,
    title: title,
    body: body,
    receivedAt: receivedAt ?? DateTime(2026, 4, 25, 10, 20),
    data: <String, dynamic>{},
  );
}
