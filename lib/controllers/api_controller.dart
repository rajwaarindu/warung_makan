import 'package:get/get.dart';
import '../models/food_model.dart';
import '../services/api_http_service.dart';
import '../services/api_dio_service.dart';

class ApiController extends GetxController {
  final ApiHttpService _httpService = ApiHttpService();
  final ApiDioService _dioService = ApiDioService();

  var foods = <Food>[].obs;
  var isLoading = false.obs;
  var useDio = false.obs; // false = HTTP, true = Dio

  /// 🔄 Ganti mode HTTP ↔ Dio
  void toggleLibrary() {
    useDio.value = !useDio.value;
  }

  /// 🌐 Fetch data utama (HTTP/Dio)
  Future<void> fetchFoods(String query) async {
    isLoading.value = true;
    foods.clear();
    try {
      List<Food> result = [];
      if (useDio.value) {
        print('🧩 Using Dio for API call...');
        result = await _dioService.fetchFoods(query);
      } else {
        print('🧩 Using HTTP for API call...');
        result = await _httpService.fetchFoods(query);
      }

      foods.assignAll(result);
      print('✅ ${result.length} items loaded from API');
    } catch (e) {
      print('❌ Error fetching data: $e');
      foods.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// 🧠 Fitur Eksperimen (Async Handling + Simulasi rekomendasi)
  Future<void> fetchFoodsWithRecommendation(String query) async {
    isLoading.value = true;
    foods.clear();
    try {
      print('🔁 Starting async parallel requests...');
      final stopwatch = Stopwatch()..start();

      // Jalankan dua fetch bersamaan
      final results = await Future.wait([
        _httpService.fetchFoods(query),
        _dioService.fetchFoods(query),
      ]);

      stopwatch.stop();
      print('⚡ Total async duration: ${stopwatch.elapsedMilliseconds} ms');

      // Gabungkan & hilangkan duplikat (berdasarkan nama)
      final merged = <String, Food>{};
      for (var list in results) {
        for (var food in list) {
          merged[food.name] = food;
        }
      }

      foods.assignAll(merged.values.toList());
      print('✅ Combined async result: ${foods.length} unique items');
    } catch (e) {
      print('❌ Error in async handling: $e');
      foods.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
