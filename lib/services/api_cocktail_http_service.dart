import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_model.dart';

class ApiCocktailHttpService {
  static const String baseUrl =
      "https://www.thecocktaildb.com/api/json/v1/1/search.php?s=";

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
    final response = await http.get(Uri.parse('$baseUrl$query'));
    stopwatch.stop();

    print('⏱️ HTTP Cocktail Response Time: ${stopwatch.elapsedMilliseconds} ms');

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final drinks = jsonData['drinks'] as List?;
      if (drinks == null) return [];
      return drinks
          .map((e) => Food.fromJson(_toMealShape(Map<String, dynamic>.from(e))))
          .toList();
    } else {
      throw Exception("HTTP Error: ${response.statusCode}");
    }
  }
}
