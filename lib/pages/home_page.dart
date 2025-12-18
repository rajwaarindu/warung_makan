import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../models/food_model.dart';
import '../widgets/food_card.dart';
import '../controllers/api_controller.dart';
import '../models/cart_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  static const Color _primary = Color(0xFF8B0000);
  static const Color _bg = Color(0xFFF6F6F8);

  late TabController _tabController;
  final ApiController apiController = Get.put(ApiController());

  final TextEditingController _foodSearchCtrl = TextEditingController(
    text: "chicken",
  );
  final TextEditingController _drinkSearchCtrl = TextEditingController(
    text: "tea",
  );

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {});
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });

    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final pos = _scrollController.position;
      if (pos.pixels >= pos.maxScrollExtent - 220) {
        if (_tabController.index == 0) {
          apiController.loadMoreFoods();
        } else {
          apiController.loadMoreDrinks();
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    _foodSearchCtrl.dispose();
    _drinkSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartModel>(context);
    final isFoodTab = _tabController.index == 0;
    final activeCtrl = isFoodTab ? _foodSearchCtrl : _drinkSearchCtrl;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        titleSpacing: 16,
        title: const Text(
          'Daftar Menu',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        actions: [
          _ScaleTap(
            onTap: () => Navigator.pushNamed(context, '/notification'),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Icon(Icons.notifications_none_rounded),
            ),
          ),
          _ScaleTap(
            onTap: () => Navigator.pushNamed(context, '/cart'),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.shopping_cart_outlined),
                ),
                if (cart.items.isNotEmpty)
                  Positioned(
                    right: 6,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 10,
                            offset: Offset(0, 3),
                            color: Color(0x33000000),
                          ),
                        ],
                      ),
                      child: Text(
                        '${cart.items.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: _primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _ScaleTap(
            onTap: () => Navigator.pushNamed(context, '/profile'),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(width: 6),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            height: 56,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorSize: TabBarIndicatorSize.label,
                labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                indicator: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                indicatorPadding: const EdgeInsets.symmetric(vertical: 6),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: "Makanan"),
                  Tab(text: "Minuman"),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Material(
              color: Colors.white,
              elevation: 10,
              shadowColor: const Color(0x22000000),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0x11000000),
                              ),
                            ),
                            child: TextField(
                              key: ValueKey(isFoodTab),
                              controller: activeCtrl,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (v) {
                                if (isFoodTab) {
                                  apiController.fetchFoods(v);
                                } else {
                                  apiController.fetchDrinks(v);
                                }
                              },
                              decoration: InputDecoration(
                                hintText: isFoodTab
                                    ? "Cari makanan (contoh: chicken)"
                                    : "Cari minuman (contoh: tea)",
                                border: InputBorder.none,
                                prefixIcon: const Icon(Icons.search),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Obx(() {
                          final isDio = apiController.useDio.value;
                          return _ScaleTap(
                            onTap: apiController.toggleLibrary,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isDio
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF111827),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                    color: Color(0x22000000),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.swap_horiz,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child: Text(
                                      isDio ? "Dio" : "HTTP",
                                      key: ValueKey(isDio),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0x11000000),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isFoodTab
                                      ? Icons.restaurant_menu
                                      : Icons.local_cafe,
                                  size: 18,
                                  color: const Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    isFoodTab
                                        ? "Default: chicken"
                                        : "Default: tea",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF374151),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _ScaleTap(
                          onTap: () {
                            if (isFoodTab) {
                              apiController.fetchFoods(activeCtrl.text);
                            } else {
                              apiController.fetchDrinks(activeCtrl.text);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16A34A),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                  color: Color(0x22000000),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.cloud_download,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Fetch",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _TabGrid(
                  scrollController: _scrollController,
                  itemsRx: apiController.foods,
                  isLoadingRx: apiController.isLoadingFoods,
                  hasMoreRx: apiController.hasMoreFoods,
                  isLoadingMoreRx: apiController.isLoadingMoreFoods,
                  onRefresh: () async =>
                      apiController.fetchFoods(_foodSearchCtrl.text),
                  emptyText: "Tidak ada data makanan.",
                ),
                _TabGrid(
                  scrollController: _scrollController,
                  itemsRx: apiController.drinks,
                  isLoadingRx: apiController.isLoadingDrinks,
                  hasMoreRx: apiController.hasMoreDrinks,
                  isLoadingMoreRx: apiController.isLoadingMoreDrinks,
                  onRefresh: () async =>
                      apiController.fetchDrinks(_drinkSearchCtrl.text),
                  emptyText: "Tidak ada data minuman.",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabGrid extends StatelessWidget {
  final ScrollController scrollController;
  final RxList<Food> itemsRx;
  final RxBool isLoadingRx;
  final RxBool hasMoreRx;
  final RxBool isLoadingMoreRx;
  final Future<void> Function() onRefresh;
  final String emptyText;

  const _TabGrid({
    required this.scrollController,
    required this.itemsRx,
    required this.isLoadingRx,
    required this.hasMoreRx,
    required this.isLoadingMoreRx,
    required this.onRefresh,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = isLoadingRx.value;
      final items = itemsRx;
      final hasMore = hasMoreRx.value;
      final isLoadingMore = isLoadingMoreRx.value;

      return Stack(
        children: [
          RefreshIndicator(
            onRefresh: onRefresh,
            child: items.isEmpty && !loading
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 28, 18, 18),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 18,
                              offset: Offset(0, 10),
                              color: Color(0x14000000),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              height: 54,
                              width: 54,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.search_off,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              emptyText,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Tarik ke bawah untuk refresh.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: _buildGrid(
                      items,
                      hasMore,
                      isLoadingMore,
                      scrollController,
                    ),
                  ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: loading
                ? Container(
                    key: const ValueKey('loading'),
                    color: Colors.black.withOpacity(0.05),
                    child: const Center(
                      child: SizedBox(
                        height: 26,
                        width: 26,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('idle')),
          ),
        ],
      );
    });
  }

  Widget _buildGrid(
    List<Food> items,
    bool hasMore,
    bool isLoadingMore,
    ScrollController controller,
  ) {
    final extra = (hasMore || isLoadingMore) ? 1 : 0;

    return GridView.builder(
      controller: controller,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      itemCount: items.length + extra,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.74,
      ),
      itemBuilder: (context, index) {
        if (index < items.length) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.96, end: 1),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) =>
                Transform.scale(scale: v, child: child),
            child: FoodCard(food: items[index]),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                blurRadius: 18,
                offset: Offset(0, 10),
                color: Color(0x14000000),
              ),
            ],
          ),
          child: const Center(
            child: SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }
}

class _ScaleTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _ScaleTap({required this.child, this.onTap});

  @override
  State<_ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<_ScaleTap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
