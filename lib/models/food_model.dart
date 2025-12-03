// lib/models/food_model.dart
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
      price: "Rp 20.000",
      imageUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? 'makanan',
      description: json['strInstructions'] ?? 'Tidak ada deskripsi',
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

  // ✅ Data lokal (Warung Makan Padang)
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
    Food(
      name: "Ikan Asam Padeh",
      price: "Rp 26.000",
      imageUrl:
          "https://i.pinimg.com/736x/e8/57/72/e8577266eadbfdf6b5b99934b0be317d.jpg",
      category: "makanan",
      description:
          "Ikan segar dimasak dalam kuah asam pedas dengan bumbu rempah tradisional yang kuat.",
    ),
    Food(
      name: "Perkedel Kentang",
      price: "Rp 8.000",
      imageUrl:
          "https://i.pinimg.com/1200x/a3/b1/8c/a3b18c057f7064b5a05cfae2d732135e.jpg",
      category: "makanan",
      description:
          "Kentang halus dibentuk bulat dan digoreng renyah, cocok sebagai pelengkap lauk.",
    ),
    Food(
      name: "Es Teh Manis",
      price: "Rp 7.000",
      imageUrl:
          "https://i.pinimg.com/736x/1b/9a/23/1b9a2382bc0fb55a1f8cea2c28e1be12.jpg",
      category: "minuman",
      description:
          "Teh manis segar dengan es batu, teman sempurna untuk makan siang yang pedas.",
    ),
    Food(
      name: "Es Jeruk",
      price: "Rp 9.000",
      imageUrl:
          "https://i.pinimg.com/736x/59/bb/fd/59bbfd2e5107ecc820fc0a8f39e1620f.jpg",
      category: "minuman",
      description:
          "Jeruk segar peras disajikan dengan es batu, asam manis yang menyegarkan.",
    ),
    Food(
      name: "Air Mineral",
      price: "Rp 5.000",
      imageUrl:
          "https://i.pinimg.com/1200x/f7/15/62/f71562e1099d6d8a7fa5ba1bcfb6f587.jpg",
      category: "minuman",
      description: "Air mineral botol dingin, pilihan sehat dan menyegarkan.",
    ),
    Food(
      name: "Teh Talua",
      price: "Rp 12.000",
      imageUrl:
          "https://i.pinimg.com/736x/48/e7/f4/48e7f4698dbd1765ad2cfbf67622aa28.jpg",
      category: "minuman",
      description:
          "Minuman khas Padang terbuat dari campuran teh, telur, dan gula, menghasilkan rasa unik dan berenergi.",
    ),
  ];
}
