class AdminFood {
  final String id;
  final String name;
  final String price;
  final String category;
  final String? description;
  final String? imagePath;
  final String imageUrl;

  AdminFood({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.description,
    this.imagePath,
    required this.imageUrl,
  });
}
