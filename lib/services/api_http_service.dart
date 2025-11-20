import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_model.dart';

class ApiHttpService {
  static const String baseUrl =
      "https://www.themealdb.com/api/json/v1/1/search.php?s=";

  Future<List<Food>> fetchFoods(String query) async {
    final stopwatch = Stopwatch()..start();
    final response = await http.get(Uri.parse('$baseUrl$query'));
    stopwatch.stop();

    print('⏱️ HTTP Response Time: ${stopwatch.elapsedMilliseconds} ms');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final meals = jsonData['meals'] as List?;
      if (meals == null) return [];
      return meals.map((e) => Food.fromJson(e)).toList();
    } else {
      throw Exception("HTTP Error: ${response.statusCode}");
    }
  }
}
