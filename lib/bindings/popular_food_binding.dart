import '../controllers/popular_food_controller.dart';

class PopularFoodBinding {
  static PopularFoodController? _controller;

  static PopularFoodController get controller {
    _controller ??= PopularFoodController();
    return _controller!;
  }
}
