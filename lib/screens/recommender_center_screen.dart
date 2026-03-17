import 'package:flutter/material.dart';

/// 推荐官中心（小院主端）
/// 小院主可以在这里挑选推荐官为自己带货直播
class RecommenderCenterScreen extends StatefulWidget {
  const RecommenderCenterScreen({super.key});

  @override
  State<RecommenderCenterScreen> createState() => _RecommenderCenterScreenState();
}

class _RecommenderCenterScreenState extends State<RecommenderCenterScreen> {
  String _selectedCategory = '全部';
  String _searchKeyword = '';

  final List<String> _categories = [
    '全部', '茶叶', '三农商品', '手工艺品', '特色美食', '水果生鲜'
  ];

  // 推荐官数据
  final List<Map<String, dynamic>> _recommenders = [
    {
      'id': 1,
      'name': '田园小芳',
      'avatar': 'https://i.pravatar.cc/150?img=1',
      'category': '茶叶',
      'fans': 125000,
      'monthlySales': 580000,
      'monthlyStreams': 45,
      'avgViewers': 1200,
      'commissionRate': 15,
      'rating': 4.9,
      'tags': ['茶叶专家', '慢生活', '品质保证'],
      'isAvailable': true,
      'products': 12,
    },
    {
      'id': 2,
      'name': '农家阿强',
      'avatar': 'https://i.pravatar.cc/150?img=2',
      'category': '三农商品',
      'fans': 89000,
      'monthlySales': 420000,
      'monthlyStreams': 38,
      'avgViewers': 800,
      'commissionRate': 18,
      'rating': 4.8,
      'tags': ['土货达人', '接地气', '真实体验'],
      'isAvailable': true,
      'products': 8,
    },
    {
      'id': 3,
      'name': '山里红',
      'avatar': 'https://i.pravatar.cc/150?img=3',
      'category': '手工艺品',
      'fans': 156000,
      'monthlySales': 720000,
      'monthlyStreams': 52,
      'avgViewers': 1500,
      'commissionRate': 20,
      'rating': 4.9,
      'tags': ['非遗传承', '手工匠心', '文化主播'],
      'isAvailable': false,
      'products': 5,
    },
    {
      'id': 4,
      'name': '田园姐姐',
      'avatar': 'https://i.pravatar.cc/150?img=4',
      'category': '特色美食',
      'fans': 68000,
      'monthlySales': 350000,
      'monthlyStreams': 32,
      'avgViewers': 600,
      'commissionRate': 12,
      'rating': 4.7,
      'tags': ['美食探店', '吃货必备', '好吃不贵'],
      'isAvailable': true,
      'products': 15,
    },
    {
      'id': 5,
      'name': '果园小哥',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'category': '水果生鲜',
      'fans': 210000,
      'monthlySales': 950000,
      'monthlyStreams': 60,
      'avgViewers': 2000,
      'commissionRate': 22,
      'rating': 4.9,
      'tags': ['水果专家', '产地直供', '新鲜到家'],
      'isAvailable': true,
      'products': 20,
    },
  ];

  List<Map<String, dynamic>> get _filteredRecommenders {
    return _recommenders.where((r) {
      final matchesCategory = _selectedCategory == '全部' ||
          r['category'] == _selectedCategory ||
          (r['tags'] as List).contains(_selectedCategory);
      final matchesSearch = _searchKeyword.isEmpty ||
          (r['name'] as String).contains(_searchKeyword) ||
          (r['category'] as String).contains(_searchKeyword);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('推荐官中心'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索栏
          _buildSearchBar(),
          
          // 分类筛选
          _buildCategoryFilter(),
          
          // 排序选项
          _buildSortOptions(),
          
          // 推荐官列表
          Expanded(
            child: _buildRecommenderList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: '搜索推荐官、擅长品类...',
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
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = category),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF1a5f3c) : Colors.grey[100],
                borderRadius: BorderRadius.circular(22),
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSortOptions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            '共 ${_filteredRecommenders.length} 位推荐官',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const Spacer(),
          _buildSortButton('销量', Icons.trending_up),
          const SizedBox(width: 8),
          _buildSortButton('粉丝', Icons.people_outline),
          const SizedBox(width: 8),
          _buildSortButton('佣金', Icons.percent),
        ],
      ),
    );
  }

  Widget _buildSortButton(String label, IconData icon) {
    return GestureDetector(
      onTap: () {},
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommenderList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredRecommenders.length,
      itemBuilder: (context, index) {
        return _buildRecommenderCard(_filteredRecommenders[index]);
      },
    );
  }

  Widget _buildRecommenderCard(Map<String, dynamic> recommender) {
    final isAvailable = recommender['isAvailable'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          // 头部信息
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // 头像
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage(recommender['avatar'] as String),
                    ),
                    if (!isAvailable)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '忙碌中',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                
                // 基本信息
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            recommender['name'] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1a5f3c).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              recommender['category'] as String,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF1a5f3c),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // 标签
                      Wrap(
                        spacing: 4,
                        children: (recommender['tags'] as List).map<Widget>((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                
                // 评分
                Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Color(0xFFFFD700)),
                        Text(
                          '${recommender['rating']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${recommender['commissionRate']}%佣金',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // 数据展示
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(
                top: BorderSide(color: Colors.grey[200]!),
                bottom: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDataItem('粉丝', _formatNumber(recommender['fans'])),
                _buildDataItem('月销', '¥${_formatNumber(recommender['monthlySales'] ~/ 10000)}万'),
                _buildDataItem('月播', '${recommender['monthlyStreams']}场'),
                _buildDataItem('均观', _formatNumber(recommender['avgViewers'])),
              ],
            ),
          ),
          
          // 操作按钮
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _viewProfile(recommender),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF1a5f3c)),
                      foregroundColor: const Color(0xFF1a5f3c),
                    ),
                    child: const Text('查看详情'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isAvailable ? () => _inviteStreamer(recommender) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1a5f3c),
                      disabledBackgroundColor: Colors.grey[300],
                    ),
                    child: Text(isAvailable ? '邀约直播' : '主播忙碌中'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1a5f3c),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  String _formatNumber(dynamic number) {
    if (number == null) return '0';
    if (number >= 10000) {
      return '${(number / 10000).toStringAsFixed(1)}w';
    }
    return number.toString();
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '筛选条件',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text('粉丝数量'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['不限', '1万+', '5万+', '10万+', '50万+']
                  .map((s) => ChoiceChip(
                        label: Text(s),
                        selected: false,
                        onSelected: (_) {},
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            const Text('佣金比例'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['不限', '10%+', '15%+', '20%+']
                  .map((s) => ChoiceChip(
                        label: Text(s),
                        selected: false,
                        onSelected: (_) {},
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a5f3c),
                ),
                child: const Text('确定'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _viewProfile(Map<String, dynamic> recommender) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecommenderProfileScreen(recommender: recommender),
      ),
    );
  }

  void _inviteStreamer(Map<String, dynamic> recommender) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(recommender['avatar'] as String),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recommender['name'] as String,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '擅长品类: ${recommender['category']}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              '邀约直播',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('邀约须知:', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Text('1. 主播入住您的小院进行直播'),
                  Text('2. 您需支付小院补贴¥300/月'),
                  Text('3. 无坑位费，按佣金比例结算'),
                  Text('4. 主播需提前7天预约'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('已向 ${recommender['name']} 发送邀约')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a5f3c),
                ),
                child: const Text('确认邀约'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 推荐官详情页面
class RecommenderProfileScreen extends StatelessWidget {
  final Map<String, dynamic> recommender;

  const RecommenderProfileScreen({super.key, required this.recommender});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recommender['name'] as String),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 头部信息
            _buildHeader(),
            
            // 数据卡片
            _buildStatsCard(),
            
            // 直播日历
            _buildCalendarCard(),
            
            // 带货商品
            _buildProductsCard(),
            
            // 邀约按钮
            _buildInviteButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1a5f3c), Color(0xFF2d8a5e)],
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: NetworkImage(recommender['avatar'] as String),
          ),
          const SizedBox(height: 16),
          Text(
            recommender['name'] as String,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: (recommender['tags'] as List).map<Widget>((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star, color: Color(0xFFFFD700), size: 20),
              const SizedBox(width: 4),
              Text(
                '${recommender['rating']}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B00),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '佣金 ${recommender['commissionRate']}%',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildProfileDataItem('粉丝数', _formatNumber(recommender['fans'])),
          _buildProfileDataItem('月销售额', '¥${_formatNumber(recommender['monthlySales'] ~/ 10000)}万'),
          _buildProfileDataItem('月直播', '${recommender['monthlyStreams']}场'),
          _buildProfileDataItem('带货商品', '${recommender['products']}个'),
        ],
      ),
    );
  }

  Widget _buildProfileDataItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1a5f3c),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '近期直播计划',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final days = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
              final isAvailable = index < 3;
              return Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isAvailable
                          ? const Color(0xFF1a5f3c)
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: isAvailable
                          ? const Icon(Icons.check, color: Colors.white, size: 20)
                          : const Icon(Icons.close, color: Colors.grey, size: 16),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    days[index],
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '擅长带货品类',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              '安吉白茶',
              '农家土鸡蛋',
              '手工竹编',
              '腊肉香肠',
              '新鲜水果',
              '土特产',
            ].map((p) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1a5f3c).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                p,
                style: const TextStyle(
                  color: Color(0xFF1a5f3c),
                  fontSize: 13,
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteButton(BuildContext context) {
    final isAvailable = recommender['isAvailable'] as bool;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isAvailable
              ? () {
                  // 显示邀约弹窗
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (context) => Container(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '邀约须知',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildInviteNoteItem('主播入住您的小院进行直播'),
                          _buildInviteNoteItem('您需支付小院补贴 ¥300/月'),
                          _buildInviteNoteItem('无坑位费，按佣金比例结算'),
                          _buildInviteNoteItem('主播需提前7天预约'),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('已向 ${recommender['name']} 发送邀约'),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1a5f3c),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: const Text('确认邀约'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1a5f3c),
            disabledBackgroundColor: Colors.grey[300],
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(
            isAvailable ? '邀约直播' : '主播忙碌中',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildInviteNoteItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: const Color(0xFF1a5f3c)),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  String _formatNumber(dynamic number) {
    if (number == null) return '0';
    if (number >= 10000) {
      return '${(number / 10000).toStringAsFixed(1)}w';
    }
    return number.toString();
  }
}
