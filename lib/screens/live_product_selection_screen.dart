import 'package:flutter/material.dart';

/// 直播选品中心
/// 推荐官选择要直播带货的商品
class LiveProductSelectionScreen extends StatefulWidget {
  const LiveProductSelectionScreen({super.key});

  @override
  State<LiveProductSelectionScreen> createState() => _LiveProductSelectionScreenState();
}

class _LiveProductSelectionScreenState extends State<LiveProductSelectionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchKeyword = '';
  
  final List<Map<String, dynamic>> _allProducts = [
    {
      'id': 1,
      'name': '安吉白茶礼盒',
      'category': '特产',
      'price': 268.0,
      'commission': 53.6,
      'commissionRate': 20,
      'stock': 50,
      'image': 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200',
      'yard': '清风小院',
      'isSelected': false,
    },
    {
      'id': 2,
      'name': '农家土鸡蛋 30枚',
      'category': '三农商品',
      'price': 88.0,
      'commission': 17.6,
      'commissionRate': 20,
      'stock': 100,
      'image': 'https://images.unsplash.com/photo-1558642452-9d2a7deb7f62?w=200',
      'yard': '稻香居',
      'isSelected': false,
    },
    {
      'id': 3,
      'name': '手工竹编工艺品',
      'category': '文创',
      'price': 168.0,
      'commission': 33.6,
      'commissionRate': 20,
      'stock': 30,
      'image': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=200',
      'yard': '云水间',
      'isSelected': false,
    },
    {
      'id': 4,
      'name': '农家腊肉 500g',
      'category': '三农商品',
      'price': 128.0,
      'commission': 25.6,
      'commissionRate': 20,
      'stock': 80,
      'image': 'https://images.unsplash.com/photo-1607492704236-6a2a7ed2c9ee?w=200',
      'yard': '稻香居',
      'isSelected': false,
    },
    {
      'id': 5,
      'name': '新鲜蔬菜礼盒',
      'category': '三农商品',
      'price': 98.0,
      'commission': 19.6,
      'commissionRate': 20,
      'stock': 60,
      'image': 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=200',
      'yard': '山海谣',
      'isSelected': false,
    },
    {
      'id': 6,
      'name': '蜂蜜礼盒 500g',
      'category': '特产',
      'price': 188.0,
      'commission': 37.6,
      'commissionRate': 20,
      'stock': 40,
      'image': 'https://images.unsplash.com/photo-1587049352846-4a222e784d38?w=200',
      'yard': '云水间',
      'isSelected': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredProducts {
    return _allProducts.where((p) {
      final matchesSearch = _searchKeyword.isEmpty ||
          p['name'].toString().contains(_searchKeyword);
      final matchesCategory = _tabController.index == 0 ||
          (_tabController.index == 1 && p['category'] == '三农商品') ||
          (_tabController.index == 2 && p['category'] == '特产') ||
          (_tabController.index == 3 && p['category'] == '文创');
      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<Map<String, dynamic>> get _selectedProducts {
    return _allProducts.where((p) => p['isSelected'] == true).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('直播选品中心'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _selectedProducts.isNotEmpty ? _showSelectedSheet : null,
            child: Text(
              '已选 ${_selectedProducts.length}',
              style: TextStyle(
                color: _selectedProducts.isNotEmpty
                    ? const Color(0xFFFF6B00)
                    : Colors.grey,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索栏
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              decoration: InputDecoration(
                hintText: '搜索',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (v) => setState(() => _searchKeyword = v),
            ),
          ),
          
          // 分类Tab
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1a5f3c),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1a5f3c),
              tabs: const [
                Tab(text: '全部'),
                Tab(text: '三农商品'),
                Tab(text: '特产'),
                Tab(text: '文创'),
              ],
            ),
          ),
          
          // 统计栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFFFF6B00).withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department, 
                           color: Color(0xFFFF6B00), size: 20),
                const SizedBox(width: 8),
                const Text('今日爆款:'),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildHotTag('安吉白茶', '+35%'),
                        _buildHotTag('土鸡蛋', '+28%'),
                        _buildHotTag('手工竹编', '+22%'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // 商品列表
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildProductGrid(),
                _buildProductGrid(),
                _buildProductGrid(),
                _buildProductGrid(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedProducts.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _startLive,
              backgroundColor: const Color(0xFFFF6B00),
              icon: const Icon(Icons.videocam),
              label: Text('开播 (${_selectedProducts.length})'),
            )
          : null,
    );
  }

  Widget _buildHotTag(String name, String increase) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF6B00)),
      ),
      child: Text(
        '$name $increase',
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFFFF6B00),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    final products = _filteredProducts;
    
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return _buildProductCard(products[index]);
      },
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () {
        setState(() {
          product['isSelected'] = !product['isSelected'];
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: product['isSelected']
              ? Border.all(color: const Color(0xFFFF6B00), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 商品图片
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: Image.network(
                    product['image'],
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                
                // 商品信息
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '¥${product['price']}',
                            style: const TextStyle(
                              color: Color(0xFFFF6B00),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B00).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '佣金${product['commissionRate']}%',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFFFF6B00),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '赚¥${product['commission']}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF1a5f3c),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.home, size: 12, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              product['yard'],
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            // 选中标记
            if (product['isSelected'])
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF6B00),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            
            // 库存告急
            if (product['stock'] < 20)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '库存紧张',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSelectedSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text(
                      '已选商品',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '共${_selectedProducts.length}件',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _selectedProducts.length,
                  itemBuilder: (context, index) {
                    final product = _selectedProducts[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          product['image'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(product['name']),
                      subtitle: Text('佣金: ¥${product['commission']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            product['isSelected'] = false;
                          });
                          if (_selectedProducts.isEmpty) {
                            Navigator.pop(context);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('预计总佣金'),
                        Text(
                          '¥${_selectedProducts.fold<double>(0, (sum, p) => sum + (p['commission'] as double)).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF6B00),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _startLive,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B00),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('开始直播'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _startLive() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('正在跳转到直播页面...'),
        backgroundColor: Color(0xFFFF6B00),
      ),
    );
  }
}
