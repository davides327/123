import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/yards_provider.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../utils/page_transitions.dart';
import 'login_screen.dart';
import 'product_detail_screen.dart';

class CartTab extends StatefulWidget {
  const CartTab({super.key});

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  List<Map<String, dynamic>> _cartItems = [];
  bool _isLoading = false;
  bool _selectAll = true;

  double get _totalPrice {
    double total = 0;
    for (var item in _cartItems) {
      if (item['selected'] == true) {
        total += (item['price'] as num) * (item['quantity'] as int);
      }
    }
    return total;
  }

  int get _selectedCount {
    return _cartItems.where((item) => item['selected'] == true).length;
  }

  @override
  void initState() {
    super.initState();
    _checkLoginAndLoadCart();
  }

  Future<void> _checkLoginAndLoadCart() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      return;
    }
    await _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/cart');
      if (response['success'] == true) {
        final items = (response['list'] as List).map((item) {
          return {
            'id': item['id'],
            'productId': item['product_id'],
            'name': item['product_name'] ?? item['product']?['name'] ?? '商品',
            'price': double.tryParse(item['price']?.toString() ?? '0') ?? 0.0,
            'image': item['product']?['image'] ?? item['product']?['cover_image'] ?? '',
            'quantity': item['quantity'] ?? 1,
            'selected': true,
          };
        }).toList();
        setState(() {
          _cartItems = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateQuantity(int itemId, int quantity) async {
    if (quantity <= 0) {
      await _removeItem(itemId);
      return;
    }
    try {
      await ApiService.put('/cart/$itemId', body: {'quantity': quantity});
      await _loadCart();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('更新失败: $e')),
      );
    }
  }

  Future<void> _removeItem(int itemId) async {
    try {
      await ApiService.delete('/cart/$itemId');
      await _loadCart();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('删除失败: $e')),
      );
    }
  }

  Future<void> _clearCart() async {
    try {
      await ApiService.delete('/cart');
      await _loadCart();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('清空失败: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isLoggedIn) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('购物车'),
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('登录后查看购物车', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('去登录'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('购物车'),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              if (_cartItems.isNotEmpty)
                TextButton(
                  onPressed: _clearCart,
                  child: const Text('清空', style: TextStyle(color: Colors.white)),
                ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _cartItems.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: _loadCart,
                            child: ListView.builder(
                              itemCount: _cartItems.length,
                              itemBuilder: (context, index) {
                                final item = _cartItems[index];
                                return _buildCartItem(item);
                              },
                            ),
                          ),
                        ),
                        _buildBottomBar(),
                      ],
                    ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('购物车为空', style: TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/mall'),
            child: const Text('去逛逛'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Checkbox(
            value: item['selected'],
            activeColor: AppTheme.primaryColor,
            onChanged: (value) {
              setState(() {
                item['selected'] = value;
              });
            },
          ),
          GestureDetector(
            onTap: () {
              if (item['productId'] != null) {
                Navigator.push(
                  context,
                  FadeUpPageRoute(page: ProductDetailScreen(productId: item['productId'])),
                );
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item['image'] != null && item['image'].isNotEmpty
                  ? Image.network(
                      item['image'],
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[200],
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? '商品',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '¥${item['price']}',
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        _buildQuantityButton(
                          icon: Icons.remove,
                          onTap: () => _updateQuantity(item['id'], (item['quantity'] as int) - 1),
                        ),
                        Container(
                          width: 36,
                          alignment: Alignment.center,
                          child: Text(
                            '${item['quantity']}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        _buildQuantityButton(
                          icon: Icons.add,
                          onTap: () => _updateQuantity(item['id'], (item['quantity'] as int) + 1),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _removeItem(item['id']),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 16, color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Checkbox(
              value: _selectAll,
              activeColor: AppTheme.primaryColor,
              onChanged: (value) {
                setState(() {
                  _selectAll = value ?? false;
                  for (var item in _cartItems) {
                    item['selected'] = _selectAll;
                  }
                });
              },
            ),
            const Text('全选', style: TextStyle(fontSize: 14)),
            const Spacer(),
            Text(
              '合计: ',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            Text(
              '¥${_totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: _selectedCount > 0
                  ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('结算功能开发中...')),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text('结算($_selectedCount)'),
            ),
          ],
        ),
      ),
    );
  }
}
