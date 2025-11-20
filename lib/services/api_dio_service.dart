import 'package:dio/dio.dart';
import '../models/food_model.dart';

class ApiDioService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://www.themealdb.com/api/json/v1/1/'))
    ..interceptors.add(LogInterceptor(responseBody: true, requestBody: true));

  Future<List<Food>> fetchFoods(String query) async {
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _dio.get('search.php?s=$query');
      stopwatch.stop();
      print('⚡ Dio Response Time: ${stopwatch.elapsedMilliseconds} ms');

      final meals = response.data['meals'] as List?;
      if (meals == null) return [];
      return meals.map((e) => Food.fromJson(e)).toList();
    } on DioException catch (e) {
      print('🚨 Dio Error: ${e.message}');
      return [];
    }
  }
}
