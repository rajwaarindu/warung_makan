import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/food_model.dart';

class FoodController extends GetxController {
  final RxList<Food> foods = <Food>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  final SupabaseClient _client = Supabase.instance.client;

  @override
  void onInit() {
    super.onInit();
    loadFoods();
  }

  Future<void> loadFoods() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final results = await Connectivity().checkConnectivity();
      final hasConnection =
      results.any((result) => result != ConnectivityResult.none);

      if (hasConnection) {
        final response = await _client
            .from('food_menu')
            .select()
            .order('created_at');

        final List<dynamic> data = response as List<dynamic>;
        final storage = _client.storage.from('food_image');

        final fetchedFoods = data.map((row) {
          final imagePath = row['image_path'] as String?;
          final imageUrl = imagePath != null && imagePath.isNotEmpty
              ? storage.getPublicUrl(imagePath)
              : '';

          return Food(
            name: row['name'] as String,
            price: row['price'] as String,
            imageUrl: imageUrl,
            category: row['category'] as String,
            description: row['description'] as String?,
          );
        }).toList();

        foods.assignAll(fetchedFoods);

        final box = Hive.box<Food>('foodsBox');
        if (box.isEmpty && Food.sampleData.isNotEmpty) {
          box.add(Food.sampleData.first);
        }
      } else {
        final box = Hive.box<Food>('foodsBox');
        if (box.isNotEmpty) {
          foods.assignAll(box.values.toList());
        } else {
          foods.assignAll(Food.sampleData.take(1).toList());
        }
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat menu';
    } finally {
      isLoading.value = false;
    }
  }
}
