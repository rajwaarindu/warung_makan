import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../controllers/food_controller.dart';
import '../models/cart_model.dart';
import '../models/food_model.dart';
import '../pages/detail_page.dart';
import '../pages/home_page.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _selectedIndex = 0;

  final FoodController foodController = Get.put(FoodController());
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Tab 0: Menu API (pakai ApiController di home_page.dart)
          const HomePage(),
          // Tab 1: Menu Lokal (Supabase + Hive fallback)
          _buildLocalMenu(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF8B0000),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud_outlined),
            label: "Menu API",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fastfood_outlined),
            label: "Menu Lokal",
          ),
        ],
      ),
    );
  }

  Widget _buildLocalMenu() {
    final cart = Provider.of<CartModel>(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Menu Lokal'),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () {
                  Navigator.pushNamed(context, '/cart');
                },
              ),
              if (cart.items.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${cart.items.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: Obx(() {
        if (foodController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // 1) Coba pakai data dari Supabase dulu
        final List<Food> remoteFoods = foodController.foods;
        if (remoteFoods.isNotEmpty) {
          return _buildFoodGrid(remoteFoods);
        }

        // 2) Kalau Supabase kosong (gagal/offline) → pakai Hive 4 menu lokal
        final box = Hive.box<Food>('foodsBox');
        List<Food> offlineFoods;
        if (box.isNotEmpty) {
          offlineFoods = box.values.toList();
        } else {
          offlineFoods = Food.sampleData;
        }

        if (offlineFoods.isEmpty) {
          // fallback terakhir → info + tombol reload supabase
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Belum ada menu lokal yang tersimpan.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: foodController.loadFoods,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B0000),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Muat dari Server'),
                ),
              ],
            ),
          );
        }

        return _buildFoodGrid(offlineFoods, isOffline: true);
      }),
    );
  }

  Widget _buildFoodGrid(List<Food> foods, {bool isOffline = false}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double maxCardWidth = 250;

        return Column(
          children: [
            if (isOffline)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text(
                  'Menampilkan menu lokal (offline)',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: foods.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: maxCardWidth,
                  childAspectRatio: 0.78,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final food = foods[index];
                  final isSelected = selectedIndex == index;

                  return GestureDetector(
                    onTapDown: (_) => setState(() => selectedIndex = index),
                    onTapUp: (_) {
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (!mounted) return;
                        setState(() => selectedIndex = null);
                      });
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPage(food: food),
                        ),
                      );
                    },
                    onTapCancel: () => setState(() => selectedIndex = null),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      transform: Matrix4.identity()
                        ..scale(isSelected ? 1.05 : 1.0),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.red.withOpacity(0.15)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(2, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                              child: Image.network(
                                food.imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) =>
                                const Icon(
                                  Icons.fastfood,
                                  size: 60,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  food.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  food.price,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
