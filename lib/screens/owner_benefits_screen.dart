import 'package:flutter/material.dart';

/// 小院主权益中心
class OwnerBenefitsScreen extends StatelessWidget {
  const OwnerBenefitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('小院主权益'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 权益卡片
            _buildBenefitCard(
              icon: Icons.inventory_2_outlined,
              iconColor: const Color(0xFF1a5f3c),
              title: '商品免费入驻',
              subtitle: '自有商品免费入驻选品平台（限1-3个品）',
              status: '已入驻 2/3',
              onTap: () => _navigateToProductEntry(context),
            ),
            
            _buildBenefitCard(
              icon: Icons.videocam_outlined,
              iconColor: const Color(0xFFFF6B00),
              title: '三农主播入住',
              subtitle: '主播入住小院直播带货（无坑位费）',
              status: '当前 3 位主播入住',
              onTap: () => _navigateToStreamerManage(context),
            ),
            
            _buildBenefitCard(
              icon: Icons.attach_money,
              iconColor: const Color(0xFF1677FF),
              title: '坑位费管理',
              subtitle: '其他小院主播带货，100元/月/主播',
              status: '本月已缴 ¥200',
              onTap: () => _navigateToSlotFee(context),
            ),
            
            _buildBenefitCard(
              icon: Icons.home_work_outlined,
              iconColor: const Color(0xFF9C27B0),
              title: '小院补贴',
              subtitle: '主播入住直播带货，享300元/月补贴',
              status: '本月补贴 ¥600',
              onTap: () => _navigateToHouseSubsidy(context),
            ),
            
            _buildBenefitCard(
              icon: Icons.local_fire_department_outlined,
              iconColor: const Color(0xFFFFD700),
              title: '爆品设计',
              subtitle: '平台为您设计适合直播带货的爆品（限1-2款）',
              status: '已设计 1 款',
              onTap: () => _navigateToHotProduct(context),
            ),
            
            _buildBenefitCard(
              icon: Icons.school_outlined,
              iconColor: const Color(0xFFE91E63),
              title: '账号指导',
              subtitle: '平台指导小院起号（视频号、抖音）',
              status: '查看指导',
              onTap: () => _navigateToAccountGuide(context),
            ),
            
            const SizedBox(height: 16),
            
            // 权益说明
            _buildBenefitsNote(),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String status,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              status,
              style: TextStyle(
                fontSize: 12,
                color: iconColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildBenefitsNote() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1a5f3c).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: const Color(0xFF1a5f3c)),
              const SizedBox(width: 8),
              const Text(
                '权益说明',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1a5f3c),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildNoteItem('商品入驻：每个小院最多可上架3款自有商品'),
          _buildNoteItem('主播入住：入住主播为您的商品直播带货'),
          _buildNoteItem('坑位费：其他主播带货需预缴坑位费'),
          _buildNoteItem('小院补贴：主播入住直播享300元/月补贴'),
          _buildNoteItem('爆品设计：平台协助打造爆款商品'),
          _buildNoteItem('账号指导：一对一指导起号运营'),
        ],
      ),
    );
  }

  Widget _buildNoteItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: Color(0xFF1a5f3c),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToProductEntry(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProductEntryScreen()),
    );
  }

  void _navigateToStreamerManage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StreamerManageScreen()),
    );
  }

  void _navigateToSlotFee(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SlotFeeScreen()),
    );
  }

  void _navigateToHouseSubsidy(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HouseSubsidyScreen()),
    );
  }

  void _navigateToHotProduct(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HotProductDesignScreen()),
    );
  }

  void _navigateToAccountGuide(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountGuideScreen()),
    );
  }
}

/// 商品入驻申请页面
class ProductEntryScreen extends StatefulWidget {
  const ProductEntryScreen({super.key});

  @override
  State<ProductEntryScreen> createState() => _ProductEntryScreenState();
}

class _ProductEntryScreenState extends State<ProductEntryScreen> {
  final List<Map<String, dynamic>> _products = [
    {
      'name': '安吉白茶礼盒',
      'status': '已上架',
      'image': 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200',
      'price': 268,
      'commission': 20,
    },
    {
      'name': '手工竹编工艺品',
      'status': '已上架',
      'image': 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=200',
      'price': 168,
      'commission': 20,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('商品入驻管理')),
      body: Column(
        children: [
          // 入驻状态
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1a5f3c).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.inventory_2, color: Color(0xFF1a5f3c)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '已入驻商品',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '剩余可入驻: ${3 - _products.length} 个',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_products.length}/3',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a5f3c),
                  ),
                ),
              ],
            ),
          ),
          
          // 商品列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                return _buildProductItem(_products[index]);
              },
            ),
          ),
          
          // 添加商品按钮
          if (_products.length < 3)
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _addProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1a5f3c),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('申请入驻新商品'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductItem(Map<String, dynamic> product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              product['image'] as String,
              width: 60,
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
                  product['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '¥${product['price']} | 佣金${product['commission']}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1a5f3c).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              product['status'] as String,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF1a5f3c),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addProduct() {
    // 跳转添加商品页面
  }
}

/// 主播管理页面
class StreamerManageScreen extends StatelessWidget {
  const StreamerManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final streamers = [
      {'name': '田园小芳', 'avatar': 'https://i.pravatar.cc/100?img=1', 'status': '入住中', 'days': 15},
      {'name': '农家阿强', 'avatar': 'https://i.pravatar.cc/100?img=2', 'status': '入住中', 'days': 8},
      {'name': '山里红', 'avatar': 'https://i.pravatar.cc/100?img=3', 'status': '已退住', 'days': 0},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('入住主播管理')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: streamers.length,
        itemBuilder: (context, index) {
          return _buildStreamerCard(streamers[index]);
        },
      ),
    );
  }

  Widget _buildStreamerCard(Map<String, dynamic> streamer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: NetworkImage(streamer['avatar'] as String),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  streamer['name'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                if (streamer['status'] == '入住中')
                  Text(
                    '已入住 ${streamer['days']} 天',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: streamer['status'] == '入住中'
                  ? const Color(0xFF1a5f3c).withOpacity(0.1)
                  : Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              streamer['status'] as String,
              style: TextStyle(
                fontSize: 12,
                color: streamer['status'] == '入住中'
                    ? const Color(0xFF1a5f3c)
                    : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 坑位费管理页面
class SlotFeeScreen extends StatelessWidget {
  const SlotFeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('坑位费管理')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 费用卡片
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1677FF), Color(0xFF40A9FF)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    '本月坑位费',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '¥200',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildFeeItem('已缴费主播', '2位'),
                      _buildFeeItem('待缴费主播', '0位'),
                    ],
                  ),
                ],
              ),
            ),
            
            // 缴费说明
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '坑位费说明',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• 每位主播每月 100 元\n• 需预缴当月费用\n• 主播为您商品带货后生效',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeeItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

/// 小院补贴页面
class HouseSubsidyScreen extends StatelessWidget {
  const HouseSubsidyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('小院补贴')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 补贴卡片
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9C27B0), Color(0xFFBA68C8)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    '本月小院补贴',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '¥600',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '2位主播入住直播',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            
            // 补贴说明
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '补贴规则',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• 主播入住小院直播带货\n• 每月享 300 元小院补贴\n• 按实际入住天数结算',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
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

/// 爆品设计页面
class HotProductDesignScreen extends StatelessWidget {
  const HotProductDesignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('爆品设计')),
      body: Column(
        children: [
          // 已设计爆品
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '已设计 1/2',
                        style: TextStyle(
                          color: Color(0xFFFFD700),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.inventory, color: Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '安吉白茶礼盒·尊享版',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '平台设计 | 适合直播带货',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // 申请设计
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('申请设计爆品'),
            ),
          ),
        ],
      ),
    );
  }
}

/// 账号指导页面
class AccountGuideScreen extends StatelessWidget {
  const AccountGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('账号指导')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGuideCard(
            platform: '视频号',
            icon: Icons.video_library,
            color: const Color(0xFF1a5f3c),
            status: '已开通',
          ),
          _buildGuideCard(
            platform: '抖音',
            icon: Icons.music_note,
            color: const Color(0xFF000000),
            status: '已开通',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.school, color: const Color(0xFFE91E63)),
                    const SizedBox(width: 8),
                    const Text(
                      '一对一指导服务',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE91E63),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  '平台运营专家一对一指导：\n• 账号定位与人设设计\n• 内容方向规划\n• 直播带货技巧\n• 粉丝运营策略',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE91E63)),
                    foregroundColor: const Color(0xFFE91E63),
                  ),
                  child: const Text('预约指导'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideCard({
    required String platform,
    required IconData icon,
    required Color color,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              platform,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1a5f3c).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF1a5f3c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
