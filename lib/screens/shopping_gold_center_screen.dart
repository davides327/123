import 'package:flutter/material.dart';

/// 购物金中心页面
/// 购物金：购买商品 + 换住小院
class ShoppingGoldCenterScreen extends StatefulWidget {
  const ShoppingGoldCenterScreen({super.key});

  @override
  State<ShoppingGoldCenterScreen> createState() => _ShoppingGoldCenterScreenState();
}

class _ShoppingGoldCenterScreenState extends State<ShoppingGoldCenterScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 购物金数据
  double _totalGold = 3000.0;
  double _usedGold = 800.0;
  double _frozenGold = 200.0;
  double get _availableGold => _totalGold - _usedGold - _frozenGold;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('购物金'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => _showGoldHistory(),
            child: const Text('明细'),
          ),
        ],
      ),
      body: Column(
        children: [
          // 购物金卡片
          _buildGoldCard(),
          
          // 使用说明
          _buildUsageGuide(),
          
          // Tab切换
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1a5f3c),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1a5f3c),
              tabs: const [
                Tab(text: '去购物'),
                Tab(text: '换住宿'),
                Tab(text: '充值'),
              ],
            ),
          ),
          
          // Tab内容
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildShoppingTab(),
                _buildStayTab(),
                _buildRechargeTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoldCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B00), Color(0xFFFF8C00)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            '购物金余额',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '¥',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                ),
              ),
              Text(
                _availableGold.toStringAsFixed(0),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildGoldStat('总购物金', '¥${_totalGold.toStringAsFixed(0)}'),
              Container(width: 1, height: 30, color: Colors.white30),
              _buildGoldStat('已使用', '¥${_usedGold.toStringAsFixed(0)}'),
              Container(width: 1, height: 30, color: Colors.white30),
              _buildGoldStat('冻结中', '¥${_frozenGold.toStringAsFixed(0)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoldStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildUsageGuide() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFF6B00).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Color(0xFFFF6B00), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '购物金可购买商城商品，也可兑换小院住宿（每月上限1000购物金/晚）',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 可用余额提示
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Text('可用购物金: ', style: TextStyle(fontSize: 14)),
              Text(
                '¥${_availableGold.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B00),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                ),
                child: const Text('去购物'),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // 热门商品
        _buildHotProducts(),
      ],
    );
  }

  Widget _buildHotProducts() {
    final products = [
      {'name': '安吉白茶礼盒', 'price': 268, 'gold': 268, 'image': 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200'},
      {'name': '农家土鸡蛋', 'price': 88, 'gold': 88, 'image': 'https://images.unsplash.com/photo-1558642452-9d2a7deb7f62?w=200'},
      {'name': '手工竹编', 'price': 168, 'gold': 168, 'image': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=200'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '热门商品',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        ...products.map((p) => _buildProductItem(p)),
      ],
    );
  }

  Widget _buildProductItem(Map<String, dynamic> product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              product['image'] as String,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B00).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '购物金 ¥${product['gold']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFFF6B00),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '¥${product['price']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _availableGold >= (product['gold'] as double)
                ? () => _buyWithGold(product)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
              disabledBackgroundColor: Colors.grey[300],
            ),
            child: const Text('兑换'),
          ),
        ],
      ),
    );
  }

  Widget _buildStayTab() {
    // 换住规则
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 换住规则
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1a5f3c).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF1a5f3c)),
                  SizedBox(width: 8),
                  Text(
                    '换住规则',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1a5f3c),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildRuleItem('• 每位会员每天限换住1次'),
              _buildRuleItem('• 每月换住上限：购物金/1000天'),
              _buildRuleItem('• 小院价格 ≤ 1000购物金/晚'),
              _buildRuleItem('• 换住成功后扣除相应购物金'),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // 可用换住天数
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '可换住 ${(_availableGold / 1000).floor()} 天',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a5f3c),
                      ),
                    ),
                    Text(
                      '（每月上限1000购物金/晚）',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _availableGold >= 1000 ? () {} : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a5f3c),
                  disabledBackgroundColor: Colors.grey[300],
                ),
                icon: const Icon(Icons.home_work),
                label: const Text('去换住'),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // 推荐小院
        _buildRecommendYards(),
      ],
    );
  }

  Widget _buildRuleItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
      ),
    );
  }

  Widget _buildRecommendYards() {
    final yards = [
      {'name': '清风小院', 'location': '浙江·安吉', 'goldPrice': 680, 'image': 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=200'},
      {'name': '云水间', 'location': '四川·都江堰', 'goldPrice': 880, 'image': 'https://images.unsplash.com/photo-1587061949409-02df41d5e562?w=200'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '换住推荐',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        ...yards.map((y) => _buildYardItem(y)),
      ],
    );
  }

  Widget _buildYardItem(Map<String, dynamic> yard) {
    final canAfford = _availableGold >= (yard['goldPrice'] as double);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              yard['image'] as String,
              width: 80,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  yard['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  yard['location'] as String,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Row(
                  children: [
                    Text(
                      '${yard['goldPrice']}购物金/晚',
                      style: const TextStyle(
                        color: Color(0xFFFF6B00),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if ((yard['goldPrice'] as int) > 1000)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '超限',
                          style: TextStyle(fontSize: 10, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: canAfford && (yard['goldPrice'] as int) <= 1000
                ? () => _exchangeStay(yard)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1a5f3c),
              disabledBackgroundColor: Colors.grey[300],
            ),
            child: const Text('兑换'),
          ),
        ],
      ),
    );
  }

  Widget _buildRechargeTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '购物金充值',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        
        // 充值套餐
        _buildRechargePackages(),
        
        const SizedBox(height: 24),
        
        // 充值说明
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('充值说明', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('• 购物金1:1等价人民币', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
              Text('• 充值后立即到账', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
              Text('• 购物金不可提现', style: TextStyle(fontSize: 13, color: Colors.grey[700])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRechargePackages() {
    final packages = [
      {'gold': 500, 'price': 500, 'bonus': 0},
      {'gold': 1000, 'price': 1000, 'bonus': 50},
      {'gold': 2000, 'price': 2000, 'bonus': 150},
      {'gold': 5000, 'price': 5000, 'bonus': 500},
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: packages.map((p) {
        return GestureDetector(
          onTap: () => _recharge(p),
          child: Container(
            width: (MediaQuery.of(context).size.width - 48) / 2,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              children: [
                Text(
                  '¥${p['gold']}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF6B00),
                  ),
                ),
                const Text('购物金'),
                if ((p['bonus'] as int) > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '送${p['bonus']}购物金',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showGoldHistory() {
    // 购物金明细
  }

  void _buyWithGold(Map<String, dynamic> product) {
    // 使用购物金购买商品
  }

  void _exchangeStay(Map<String, dynamic> yard) {
    // 兑换住宿
  }

  void _recharge(Map<String, dynamic> package) {
    // 充值购物金
  }
}
