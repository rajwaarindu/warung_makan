import 'package:hive/hive.dart';

part 'food_model.g.dart';

@HiveType(typeId: 0)
class Food extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String price;

  @HiveField(2)
  final String imageUrl;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final String? description;

  Food({
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.description,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      name: json['strMeal'] ?? 'Tidak diketahui',
      price: 'Rp 20.000',
      imageUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? 'makanan',
      description: json['strInstructions'] ?? 'Tidak ada deskripsi',
    );
  }

  factory Food.fromSupabase(Map<String, dynamic> data) {
    return Food(
      name: data['name'] as String? ?? 'Tidak diketahui',
      price: data['price'] as String? ?? 'Rp 0',
      imageUrl: data['image_url'] as String? ?? '',
      category: data['category'] as String? ?? 'makanan',
      description: data['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'description': description,
    };
  }

  // 👉 Fallback utama ketika butuh 1 menu lokal
  static Food offlineFallback() => sampleData.first;

  // 👉 4 menu default yang disimpan ke Hive (offline)
  static List<Food> sampleData = [
    Food(
      name: "Rendang Daging",
      price: "Rp 28.000",
      imageUrl:
      "https://i.pinimg.com/736x/3e/bb/15/3ebb15899546fec87c3e9d51abb0a019.jpg",
      category: "makanan",
      description:
      "Daging sapi dimasak perlahan dengan santan dan rempah khas Minang hingga empuk dan berbumbu kaya rasa.",
    ),
    Food(
      name: "Ayam Pop",
      price: "Rp 25.000",
      imageUrl:
      "https://i.pinimg.com/1200x/a7/7d/91/a77d9130567ba97e5606002c79c61e86.jpg",
      category: "makanan",
      description:
      "Ayam goreng khas Padang berwarna pucat dengan cita rasa gurih, disajikan dengan sambal lado tomat.",
    ),
    Food(
      name: "Gulai Nangka",
      price: "Rp 18.000",
      imageUrl:
      "https://i.pinimg.com/736x/de/62/01/de6201db26a18765599ab7ae37ec02ad.jpg",
      category: "makanan",
      description:
      "Nangka muda dimasak dalam kuah santan kuning dengan bumbu rempah yang harum dan menggugah selera.",
    ),
    Food(
      name: "Dendeng Balado",
      price: "Rp 27.000",
      imageUrl:
      "https://i.pinimg.com/736x/06/4f/0e/064f0e6d3e7121e55b6521aa62af3fdd.jpg",
      category: "makanan",
      description:
      "Irisan daging sapi tipis digoreng kering dan dilumuri sambal balado pedas merah khas Minang.",
    ),
  ];
}
