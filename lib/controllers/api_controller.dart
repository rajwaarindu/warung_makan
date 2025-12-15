import 'dart:math';

import 'package:get/get.dart';
import '../models/food_model.dart';
import '../services/api_http_service.dart';
import '../services/api_dio_service.dart';
import '../services/api_cocktail_http_service.dart';
import '../services/api_cocktail_dio_service.dart';


class ApiController extends GetxController {
  final ApiHttpService _httpService = ApiHttpService();
  final ApiDioService _dioService = ApiDioService();

  final ApiCocktailHttpService _cocktailHttpService = ApiCocktailHttpService();
  final ApiCocktailDioService _cocktailDioService = ApiCocktailDioService();


  final foods = <Food>[].obs;
  final drinks = <Food>[].obs;

  final isLoadingFoods = false.obs;
  final isLoadingDrinks = false.obs;

  final isLoadingMoreFoods = false.obs;
  final isLoadingMoreDrinks = false.obs;

  final hasMoreFoods = false.obs;
  final hasMoreDrinks = false.obs;

  final useDio = false.obs;

  final int _pageSize = 10;

  List<Food> _foodBuffer = [];
  int _foodCursor = 0;

  List<Food> _drinkBuffer = [];
  int _drinkCursor = 0;

  @override
  void onInit() {
    super.onInit();
    fetchFoods('chicken');
    fetchDrinks('tea');
  }

  void toggleLibrary() {
    useDio.value = !useDio.value;
  }

  void _resetFoodPaging(List<Food> all) {
    _foodBuffer = all;
    _foodCursor = 0;
    foods.clear();
    _appendNextFoodPage();
  }

  void _appendNextFoodPage() {
    if (_foodCursor >= _foodBuffer.length) {
      hasMoreFoods.value = false;
      return;
    }

    final end = min(_foodCursor + _pageSize, _foodBuffer.length);
    foods.addAll(_foodBuffer.sublist(_foodCursor, end));
    _foodCursor = end;
    hasMoreFoods.value = _foodCursor < _foodBuffer.length;
  }

  void _resetDrinkPaging(List<Food> all) {
    _drinkBuffer = all;
    _drinkCursor = 0;
    drinks.clear();
    _appendNextDrinkPage();
  }

  void _appendNextDrinkPage() {
    if (_drinkCursor >= _drinkBuffer.length) {
      hasMoreDrinks.value = false;
      return;
    }

    final end = min(_drinkCursor + _pageSize, _drinkBuffer.length);
    drinks.addAll(_drinkBuffer.sublist(_drinkCursor, end));
    _drinkCursor = end;
    hasMoreDrinks.value = _drinkCursor < _drinkBuffer.length;
  }

  Future<void> loadMoreFoods() async {
    if (isLoadingFoods.value || isLoadingMoreFoods.value) return;
    if (!hasMoreFoods.value) return;

    isLoadingMoreFoods.value = true;
    try {
      _appendNextFoodPage();
    } finally {
      isLoadingMoreFoods.value = false;
    }
  }

  Future<void> loadMoreDrinks() async {
    if (isLoadingDrinks.value || isLoadingMoreDrinks.value) return;
    if (!hasMoreDrinks.value) return;

    isLoadingMoreDrinks.value = true;
    try {
      _appendNextDrinkPage();
    } finally {
      isLoadingMoreDrinks.value = false;
    }
  }

  Future<void> fetchFoods(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    isLoadingFoods.value = true;
    isLoadingMoreFoods.value = false;
    hasMoreFoods.value = false;

    try {
      List<Food> result = [];
      if (useDio.value) {
        result = await _dioService.fetchFoods(q);
      } else {
        result = await _httpService.fetchFoods(q);
      }
      _resetFoodPaging(result);
    } catch (_) {
      foods.clear();
      _foodBuffer = [];
      _foodCursor = 0;
      hasMoreFoods.value = false;
    } finally {
      isLoadingFoods.value = false;
    }
  }

  Future<void> fetchDrinks(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    isLoadingDrinks.value = true;
    isLoadingMoreDrinks.value = false;
    hasMoreDrinks.value = false;

    try {
      List<Food> result = [];
      if (useDio.value) {
        result = await _cocktailDioService.fetchDrinks(q);
      } else {
        result = await _cocktailHttpService.fetchDrinks(q);
      }
      _resetDrinkPaging(result);
    } catch (_) {
      drinks.clear();
      _drinkBuffer = [];
      _drinkCursor = 0;
      hasMoreDrinks.value = false;
    } finally {
      isLoadingDrinks.value = false;
    }
  }
}
