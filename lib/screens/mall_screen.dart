import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/yards_provider.dart';
import '../models/product.dart';
import '../utils/theme.dart';
import '../utils/page_transitions.dart';
import 'product_detail_screen.dart';

/// 伴隐商城 - 4个二级栏目 + 三级分类
class MallScreen extends StatefulWidget {
  const MallScreen({super.key});

  @override
  State<MallScreen> createState() => _MallScreenState();
}

class _MallScreenState extends State<MallScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedSubIndex = 0;

  final List<Map<String, dynamic>> _categories = [
    {
      'title': '限时抢购',
      'icon': Icons.flash_on,
      'color': const Color(0xFFFF5722),
      'subs': ['全部', '今日特价', '限时秒杀', '清仓特卖'],
    },
    {
      'title': '药食同源',
      'icon': Icons.local_pharmacy,
      'color': const Color(0xFF9C27B0),
      'subs': ['全部', '滋补养生', '药膳食材', '养生茶饮'],
    },
    {
      'title': '三农生态',
      'icon': Icons.eco,
      'color': const Color(0xFF4CAF50),
      'subs': ['全部', '茶叶', '粮油', '蔬菜', '水果', '干货'],
    },
    {
      'title': '非遗文创',
      'icon': Icons.palette,
      'color': const Color(0xFFE91E63),
      'subs': ['全部', '竹编', '陶瓷', '扎染', '刺绣'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() => _selectedSubIndex = 0);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        title: const Text('伴隐商城'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: 搜索
            }, 
            icon: const Icon(Icons.search)
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: const Color(0xFFFFD700),
          indicatorWeight: 3,
          tabs: _categories.map((cat) => Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(cat['icon'] as IconData, size: 18),
                const SizedBox(width: 4),
                Text(cat['title'] as String),
              ],
            ),
          )).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _categories.map((cat) => _CategoryPage(
          category: cat,
          selectedIndex: _selectedSubIndex,
          onSubSelected: (index) => setState(() => _selectedSubIndex = index),
        )).toList(),
      ),
    );
  }
}

/// 分类页面
class _CategoryPage extends StatelessWidget {
  final Map<String, dynamic> category;
  final int selectedIndex;
  final Function(int) onSubSelected;

  const _CategoryPage({
    required this.category,
    required this.selectedIndex,
    required this.onSubSelected,
  });

  @override
  Widget build(BuildContext context) {
    final subs = category['subs'] as List;
    final color = category['color'] as Color;
    final selectedSub = subs[selectedIndex] as String;

    return Consumer<YardsProvider>(
      builder: (context, provider, _) {
        // 根据分类筛选商品
        List<Product> products = provider.products;
        if (selectedSub != '全部') {
          products = products.where((p) => 
            p.category?.contains(selectedSub) == true ||
            p.tags?.any((t) => t.contains(selectedSub)) == true
          ).toList();
        }

        // 如果当前分类无商品，显示前6个
        if (products.isEmpty && selectedSub != '全部') {
          products = provider.products.take(6).toList();
        }

        return CustomScrollView(
          slivers: [
            // 三级分类标签
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '分类筛选',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List.generate(subs.length, (index) => 
                        _buildFilterChip(subs[index] as String, color, 
                          isSelected: index == selectedIndex,
                          onTap: () => onSubSelected(index),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 商品网格
            if (provider.isLoading && products.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (products.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(48),
                  child: Column(
                    children: [
                      Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('暂无商品', style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _ProductCard(
                      product: products[index],
                      color: color,
                    ),
                    childCount: products.length.clamp(0, 20),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip(String label, Color color, {bool isSelected = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isSelected ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}

/// 商品卡片
class _ProductCard extends StatelessWidget {
  final Product product;
  final Color color;

  const _ProductCard({
    required this.product,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        FadeUpPageRoute(page: ProductDetailScreen(productId: product.id)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 图片
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CachedNetworkImage(
                      imageUrl: product.image ?? product.coverImage ?? '',
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: Colors.grey[200]),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                // 分类标签
                if (product.category != null)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        product.category!,
                        style: const TextStyle(fontSize: 10, color: Colors.white),
                      ),
                    ),
                  ),
                // 热销标签
                if (product.stock > 100)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Text('热销', style: TextStyle(fontSize: 10, color: Colors.white)),
                    ),
                  ),
              ],
            ),
            // 内容
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 标题
                  Text(
                    product.name,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  // 价格
                  Row(
                    children: [
                      Text(
                        '¥${product.price}',
                        style: TextStyle(
                          fontSize: 18,
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (product.originalPrice != null && product.originalPrice! > product.price) ...[
                        const SizedBox(width: 4),
                        Text(
                          '¥${product.originalPrice}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  // 销量
                  Text(
                    '已售 ${product.stock}件',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
