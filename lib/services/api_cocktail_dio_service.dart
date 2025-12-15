import 'package:dio/dio.dart';
import '../models/food_model.dart';

class ApiCocktailDioService {
  final Dio _dio =
  Dio(BaseOptions(baseUrl: 'https://www.thecocktaildb.com/api/json/v1/1/'))
    ..interceptors.add(LogInterceptor(responseBody: true, requestBody: true));

  Map<String, dynamic> _toMealShape(Map<String, dynamic> d) {
    return {
      'idMeal': d['idDrink'],
      'strMeal': d['strDrink'],
      'strMealThumb': d['strDrinkThumb'],
      'strCategory': d['strCategory'],
      'strInstructions': d['strInstructions'],
      'strArea': '',
      'strTags': d['strTags'],
    };
  }

  Future<List<Food>> fetchDrinks(String query) async {
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _dio.get('search.php?s=$query');
      stopwatch.stop();
      print('⚡ Dio Cocktail Response Time: ${stopwatch.elapsedMilliseconds} ms');

      final drinks = response.data['drinks'] as List?;
      if (drinks == null) return [];
      return drinks
          .map((e) => Food.fromJson(_toMealShape(Map<String, dynamic>.from(e))))
          .toList();
    } on DioException catch (e) {
      print('🚨 Dio Error: ${e.message}');
      return [];
    }
  }
}
