import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../utils/page_transitions.dart';
import 'yard_detail_screen_v2.dart';

/// 商品详情页 - 京东风格
class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? product;
  List<String> images = [];
  bool isLoading = true;
  int _currentImageIndex = 0;
  int _quantity = 1;
  bool _isCollected = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final response = await ApiService.get('/products/${widget.productId}');
      if (response['success']) {
        // 兼容两种返回格式：product 或 data
        final p = Product.fromJson(response['product'] ?? response['data']);
        setState(() {
          product = p;
          // 使用多图或单图
          if (p.images != null && p.images!.isNotEmpty) {
            images = p.images!;
          } else if (p.coverImage != null) {
            images = [p.coverImage!];
          }
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (product == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
        body: const Center(child: Text('商品不存在')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // 商品图片轮播
              SliverToBoxAdapter(child: _buildImageSection()),
              
              // 价格区域
              SliverToBoxAdapter(child: _buildPriceSection()),
              
              // 商品介绍
              SliverToBoxAdapter(child: _buildDescriptionSection()),
              
              // 来源小院
              if (product!.yardId != null)
                SliverToBoxAdapter(child: _buildYardSection()),
              
              // 底部占位
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          
          // 顶部导航
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopBar(),
          ),
          
          // 底部购买栏
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      color: Colors.white,
      child: Stack(
        children: [
          if (images.isNotEmpty)
            CarouselSlider(
              options: CarouselOptions(
                height: 375,
                viewportFraction: 1,
                enableInfiniteScroll: images.length > 1,
                onPageChanged: (index, _) => setState(() => _currentImageIndex = index),
              ),
              items: images.map((url) => GestureDetector(
                onTap: () => _showImageGallery(),
                child: CachedNetworkImage(
                  imageUrl: url,
                  height: 375,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: Colors.grey[200]),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, size: 60, color: Colors.grey),
                  ),
                ),
              )).toList(),
            )
          else
            Container(
              height: 375,
              color: Colors.grey[200],
              child: const Center(child: Icon(Icons.image, size: 60, color: Colors.grey)),
            ),
          
          // 图片指示器
          if (images.length > 1)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedSmoothIndicator(
                  activeIndex: _currentImageIndex,
                  count: images.length,
                  effect: const WormEffect(
                    dotWidth: 8,
                    dotHeight: 8,
                    activeDotColor: Colors.white,
                    dotColor: Colors.white54,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 价格行
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('¥', style: TextStyle(fontSize: 18, color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
              Text(
                '${product!.price.toInt()}',
                style: const TextStyle(fontSize: 32, color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              if (product!.originalPrice != null && product!.originalPrice! > product!.price)
                Text(
                  '¥${product!.originalPrice!.toInt()}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey, decoration: TextDecoration.lineThrough),
                ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('会员价', style: TextStyle(fontSize: 10, color: AppTheme.accentColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 商品名称
          Text(
            product!.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          if (product!.description != null && product!.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              product!.description!,
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          // 标签
          Row(
            children: [
              if (product!.stock > 0)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('库存 ${product!.stock}', style: TextStyle(fontSize: 12, color: Colors.green[700])),
                ),
              if (product!.category != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(product!.category!, style: const TextStyle(fontSize: 12, color: AppTheme.primaryColor)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '商品详情',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 16),
          // 展示更多图片
          if (images.length > 1)
            Column(
              children: images.map((url) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(height: 200, color: Colors.grey[200]),
                    errorWidget: (_, __, ___) => Container(height: 200, color: Colors.grey[200]),
                  ),
                ),
              )).toList(),
            ),
          if (product!.description != null && product!.description!.isNotEmpty)
            Text(
              product!.description!,
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.8),
            ),
        ],
      ),
    );
  }

  Widget _buildYardSection() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '来源小院',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                FadeUpPageRoute(page: YardDetailScreenV2(yardId: product!.yardId!)),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.home_work_outlined, color: AppTheme.primaryColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      product!.yardName ?? '查看小院详情',
                      style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppTheme.textTertiary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 80,
      padding: const EdgeInsets.only(top: 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withOpacity(0.3), Colors.transparent],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Row(
            children: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                  child: Icon(
                    _isCollected ? Icons.favorite : Icons.favorite_border,
                    color: _isCollected ? Colors.red : Colors.white,
                    size: 20,
                  ),
                ),
                onPressed: () => setState(() => _isCollected = !_isCollected),
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                  child: const Icon(Icons.share, color: Colors.white, size: 20),
                ),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4)),
        ],
      ),
      child: Row(
        children: [
          // 数量选择
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, size: 18),
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
                Text('$_quantity', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add, size: 18),
                  onPressed: _quantity < (product?.stock ?? 99) ? () => setState(() => _quantity++) : null,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // 立即购买
          Expanded(
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: Text('立即购买 · ¥${(product!.price * _quantity).toInt()}'),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageGallery() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ImageGalleryScreen(images: images, initialIndex: _currentImageIndex),
      ),
    );
  }
}

class _ImageGalleryScreen extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  
  const _ImageGalleryScreen({required this.images, this.initialIndex = 0});

  @override
  State<_ImageGalleryScreen> createState() => _ImageGalleryScreenState();
}

class _ImageGalleryScreenState extends State<_ImageGalleryScreen> {
  late PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.initialIndex);
    _currentIndex = widget.initialIndex;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1}/${widget.images.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (_, index) => InteractiveViewer(
          child: Center(
            child: CachedNetworkImage(
              imageUrl: widget.images[index],
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
