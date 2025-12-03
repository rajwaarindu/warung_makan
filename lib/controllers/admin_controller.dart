import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_model.dart';

class AdminController extends GetxController {
  static const String adminEmail = 'adminwarung@gmail.com';
  static const String adminPassword = 'admin1234';
  static bool isAdminLoggedIn = false;

  final SupabaseClient _client = Supabase.instance.client;

  final RxList<AdminFood> foods = <AdminFood>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  bool get isAdmin {
    if (isAdminLoggedIn) {
      return true;
    }
    final user = _client.auth.currentUser;
    return user != null && user.email == adminEmail;
  }

  @override
  void onInit() {
    super.onInit();
    if (isAdmin) {
      fetchFoods();
    }
  }

  String _formatPrice(String raw) {
    final numeric = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (numeric.isEmpty) {
      return 'Rp 0';
    }
    final value = int.parse(numeric);
    final formatter = NumberFormat.decimalPattern('id_ID');
    return 'Rp ${formatter.format(value)}';
  }

  Future<void> fetchFoods() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final data = await _client.from('food_menu').select().order('created_at');
      final storage = _client.storage.from('food_image');

      final list = (data as List<dynamic>).map((raw) {
        final row = raw as Map<String, dynamic>;
        final imagePath = row['image_path'] as String?;
        final imageUrl = imagePath != null && imagePath.isNotEmpty
            ? storage.getPublicUrl(imagePath)
            : '';
        return AdminFood(
          id: row['id'].toString(),
          name: row['name'] as String,
          price: row['price'] as String,
          category: row['category'] as String,
          description: row['description'] as String?,
          imagePath: imagePath,
          imageUrl: imageUrl,
        );
      }).toList();

      foods.assignAll(list);
    } catch (_) {
      errorMessage.value = 'Gagal memuat data menu';
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> createFood({
    required String name,
    required String price,
    required String category,
    String? description,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    try {
      final formattedPrice = _formatPrice(price);
      final storage = _client.storage.from('food_image');

      String? imagePath;
      if (imageBytes != null && imageFileName != null) {
        final sanitizedName = imageFileName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9\.\-]'), '_');
        final path =
            'foods/${DateTime.now().millisecondsSinceEpoch}_$sanitizedName';
        await storage.uploadBinary(path, imageBytes);
        imagePath = path;
      }

      final insertData = {
        'name': name,
        'price': formattedPrice,
        'category': category,
        'description': description,
        'image_path': imagePath,
      };

      final result = await _client
          .from('food_menu')
          .insert(insertData)
          .select()
          .single();

      final path = result['image_path'] as String?;
      final imageUrl =
      path != null && path.isNotEmpty ? storage.getPublicUrl(path) : '';

      final newFood = AdminFood(
        id: result['id'].toString(),
        name: result['name'] as String,
        price: result['price'] as String,
        category: result['category'] as String,
        description: result['description'] as String?,
        imagePath: path,
        imageUrl: imageUrl,
      );

      foods.add(newFood);
      errorMessage.value = null;
      return null;
    } catch (error) {
      final message = 'Gagal menyimpan menu: $error';
      errorMessage.value = message;
      return message;
    }
  }

  Future<String?> updateFood({
    required String id,
    required String name,
    required String price,
    required String category,
    String? description,
    Uint8List? newImageBytes,
    String? newImageFileName,
  }) async {
    try {
      final formattedPrice = _formatPrice(price);
      final storage = _client.storage.from('food_image');

      String? imagePath;
      final index = foods.indexWhere((f) => f.id == id);
      if (index != -1) {
        imagePath = foods[index].imagePath;
      }

      if (newImageBytes != null && newImageFileName != null) {
        final sanitizedName = newImageFileName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9\.\-]'), '_');
        final path =
            'foods/${DateTime.now().millisecondsSinceEpoch}_$sanitizedName';
        await storage.uploadBinary(path, newImageBytes);
        imagePath = path;
      }

      final updateData = {
        'name': name,
        'price': formattedPrice,
        'category': category,
        'description': description,
        'image_path': imagePath,
      };

      final result = await _client
          .from('food_menu')
          .update(updateData)
          .eq('id', id)
          .select()
          .single();

      final path = result['image_path'] as String?;
      final imageUrl =
      path != null && path.isNotEmpty ? storage.getPublicUrl(path) : '';

      final updatedFood = AdminFood(
        id: result['id'].toString(),
        name: result['name'] as String,
        price: result['price'] as String,
        category: result['category'] as String,
        description: result['description'] as String?,
        imagePath: path,
        imageUrl: imageUrl,
      );

      final updateIndex = foods.indexWhere((f) => f.id == id);
      if (updateIndex != -1) {
        foods[updateIndex] = updatedFood;
      }
      errorMessage.value = null;
      return null;
    } catch (error) {
      final message = 'Gagal memperbarui menu: $error';
      errorMessage.value = message;
      return message;
    }
  }

  Future<bool> deleteFood(String id) async {
    try {
      await _client.from('food_menu').delete().eq('id', id);
      foods.removeWhere((f) => f.id == id);
      errorMessage.value = null;
      return true;
    } catch (error) {
      errorMessage.value = 'Gagal menghapus menu: $error';
      return false;
    }
  }
}
