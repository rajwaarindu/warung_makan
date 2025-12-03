import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/food_model.dart';

class PopularFoodController {
  final SupabaseClient _client = Supabase.instance.client;

  Future<Food?> fetchMostPopularFood() async {
    try {
      final response = await _client
          .from('payment_history')
          .select('food_ordered');

      if (response is! List) {
        return null;
      }

      final data = response as List;
      final Map<String, int> counts = {};

      for (final raw in data) {
        final row = raw as Map<String, dynamic>;
        final ordered = row['food_ordered'] as String? ?? '';
        if (ordered.isEmpty) {
          continue;
        }

        final parts = ordered.split(',');
        for (var part in parts) {
          final name = part.trim();
          if (name.isEmpty) {
            continue;
          }
          counts[name] = (counts[name] ?? 0) + 1;
        }
      }

      if (counts.isEmpty) {
        return null;
      }

      String topName = counts.keys.first;
      int topCount = counts[topName] ?? 0;

      counts.forEach((name, count) {
        if (count > topCount) {
          topName = name;
          topCount = count;
        }
      });

      final menuRow = await _client
          .from('food_menu')
          .select()
          .eq('name', topName)
          .limit(1)
          .maybeSingle();

      if (menuRow == null) {
        return Food(
          name: topName,
          price: 'Rp 0',
          imageUrl: '',
          category: 'makanan',
          description: null,
        );
      }

      final storage = _client.storage.from('food_image');
      final imagePath = menuRow['image_path'] as String?;
      final imageUrl = imagePath != null && imagePath.isNotEmpty
          ? storage.getPublicUrl(imagePath)
          : '';

      return Food(
        name: menuRow['name'] as String? ?? topName,
        price: menuRow['price'] as String? ?? 'Rp 0',
        imageUrl: imageUrl,
        category: menuRow['category'] as String? ?? 'makanan',
        description: menuRow['description'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}
