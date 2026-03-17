import 'package:flutter/material.dart';

/// 推荐官权益中心
/// 伴隐推荐官的专属权益页面
class RecommenderBenefitsScreen extends StatelessWidget {
  const RecommenderBenefitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('推荐官权益'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 会员状态卡片
            _buildMemberStatusCard(),
            
            // 购物金
            _buildShoppingGoldSection(),
            
            // 直播补贴
            _buildLiveSubsidySection(),
            
            // 换住权益
            _buildStayBenefitSection(),
            
            // 素材中心
            _buildContentCenterSection(),
            
            // 直播培训
            _buildLiveTrainingSection(),
            
            // AI智能体
            _buildAISection(),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberStatusCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1a5f3c), Color(0xFF2d8a5e)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(Icons.card_membership, color: Color(0xFF1a5f3c)),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '伴隐推荐官',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '有效期至 2026-09-11',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '半年会员',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusItem('购物金', '¥3000', Colors.white),
              Container(width: 1, height: 40, color: Colors.white30),
              _buildStatusItem('直播补贴', '¥500/月', Colors.white),
              Container(width: 1, height: 40, color: Colors.white30),
              _buildStatusItem('换住天数', '60天', Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildShoppingGoldSection() {
    return _buildBenefitSection(
      title: '购物金',
      icon: Icons.account_balance_wallet,
      iconColor: const Color(0xFFFF6B00),
      items: [
        {'label': '当前购物金', 'value': '¥3000', 'status': '可使用'},
        {'label': '已使用', 'value': '¥800', 'status': ''},
        {'label': '即将过期', 'value': '¥0', 'status': '无'},
      ],
      action: '去购物',
      onTap: () {},
    );
  }

  Widget _buildLiveSubsidySection() {
    return _buildBenefitSection(
      title: '直播带货补贴',
      icon: Icons.videocam,
      iconColor: const Color(0xFFE91E63),
      items: [
        {'label': '本月补贴', 'value': '¥500', 'status': '待领取'},
        {'label': '已选品数', 'value': '10/20', 'status': '个'},
        {'label': '累计补贴', 'value': '¥1,500', 'status': '已发放'},
      ],
      action: '选品中心',
      onTap: () {},
    );
  }

  Widget _buildStayBenefitSection() {
    return _buildBenefitSection(
      title: '自由换住权益',
      icon: Icons.home_work,
      iconColor: const Color(0xFF1a5f3c),
      items: [
        {'label': '剩余天数', 'value': '60天', 'status': '可预约'},
        {'label': '已使用', 'value': '0天', 'status': ''},
        {'label': '有效期限', 'value': '2026-09-11', 'status': ''},
      ],
      action: '去预约',
      onTap: () {},
    );
  }

  Widget _buildContentCenterSection() {
    return _buildBenefitSection(
      title: '素材中心',
      icon: Icons.content_copy,
      iconColor: const Color(0xFF9C27B0),
      items: [
        {'label': 'IP脚本', 'value': '60条', 'status': '可领取'},
        {'label': '已领取', 'value': '15条', 'status': ''},
        {'label': '本月更新', 'value': '+5条', 'status': 'NEW'},
      ],
      action: '素材库',
      onTap: () {},
    );
  }

  Widget _buildLiveTrainingSection() {
    return _buildBenefitSection(
      title: '直播培训',
      icon: Icons.school,
      iconColor: const Color(0xFF1677FF),
      items: [
        {'label': '本月话术', 'value': '1套', 'status': '可下载'},
        {'label': '已下载', 'value': '0套', 'status': ''},
        {'label': '下期更新', 'value': '3天后', 'status': ''},
      ],
      action: '查看详情',
      onTap: () {},
    );
  }

  Widget _buildAISection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.smart_toy, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI口播智能体',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '价值 ¥2980 | 全年会员专享',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF667eea),
            ),
            child: const Text('立即领取'),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Map<String, String>> items,
    required String action,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onTap,
                child: Row(
                  children: [
                    Text(
                      action,
                      style: TextStyle(
                        fontSize: 13,
                        color: iconColor,
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: iconColor),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: items.map((item) {
              return Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['value'] ?? '',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: item['status']?.contains('待领取') == true
                                ? const Color(0xFFFF6B00)
                                : Colors.black,
                          ),
                        ),
                        if (item['status'] == 'NEW')
                          Container(
                            margin: const EdgeInsets.only(left: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'NEW',
                              style: TextStyle(
                                fontSize: 8,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['label'] ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (item['status']?.isNotEmpty == true &&
                        item['status'] != 'NEW')
                      Text(
                        item['status'] ?? '',
                        style: TextStyle(
                          fontSize: 10,
                          color: item['status'] == '可使用' ||
                                  item['status'] == '可预约' ||
                                  item['status'] == '可领取' ||
                                  item['status'] == '可下载'
                              ? const Color(0xFF1a5f3c)
                              : Colors.grey,
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// 素材中心页面
class ContentCenterScreen extends StatefulWidget {
  const ContentCenterScreen({super.key});

  @override
  State<ContentCenterScreen> createState() => _ContentCenterScreenState();
}

class _ContentCenterScreenState extends State<ContentCenterScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedCategory = 0;

  final List<String> _categories = ['全部', '人设脚本', '直播话术', '文案素材', '视频模板'];

  final List<Map<String, dynamic>> _materials = [
    {
      'title': '三农人设 - 返乡创业者',
      'type': '脚本',
      'status': '未领取',
      'words': 500,
    },
    {
      'title': '三农人设 - 田园生活家',
      'type': '脚本',
      'status': '已领取',
      'words': 800,
    },
    {
      'title': '三农商品直播话术 - 茶叶篇',
      'type': '话术',
      'status': '未领取',
      'words': 1200,
    },
    {
      'title': '直播间开场话术模板',
      'type': '话术',
      'status': '已领取',
      'words': 600,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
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
        title: const Text('素材中心'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: const Color(0xFF1a5f3c),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF1a5f3c),
          tabs: _categories.map((c) => Tab(text: c)).toList(),
        ),
      ),
      body: Column(
        children: [
          // 统计
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1a5f3c).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('总素材', '60+'),
                _buildStatItem('已领取', '15'),
                _buildStatItem('本月新增', '5'),
              ],
            ),
          ),
          
          // 素材列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _materials.length,
              itemBuilder: (context, index) {
                return _buildMaterialCard(_materials[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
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
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialCard(Map<String, dynamic> material) {
    final isReceived = material['status'] == '已领取';
    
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
              color: isReceived
                  ? const Color(0xFF1a5f3c).withOpacity(0.1)
                  : Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              material['type'] == '脚本' ? Icons.description : Icons.mic,
              color: isReceived ? const Color(0xFF1a5f3c) : Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  material['title'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      material['type'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${material['words']}字',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: isReceived ? Colors.grey[300] : const Color(0xFF1a5f3c),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: Text(isReceived ? '查看' : '领取'),
          ),
        ],
      ),
    );
  }
}

/// 直播话术页面
class LiveScriptScreen extends StatelessWidget {
  const LiveScriptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('本月直播话术')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 话术卡片
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1677FF), Color(0xFF40A9FF)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '2026年3月',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.cloud_download, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  '三农商品直播话术合集',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '含：开场话术、商品介绍、逼单话术、互动技巧',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1677FF),
                  ),
                  child: const Text('下载完整版'),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 话术大纲
          _buildOutlineSection(),
        ],
      ),
    );
  }

  Widget _buildOutlineSection() {
    final outline = [
      {'title': '第一章：开场话术', 'duration': '3分钟', 'status': '已完成'},
      {'title': '第二章：商品介绍', 'duration': '5分钟', 'status': '已完成'},
      {'title': '第三章：价值塑造', 'duration': '4分钟', 'status': '已完成'},
      {'title': '第四章：逼单技巧', 'duration': '3分钟', 'status': '已完成'},
      {'title': '第五章：互动答疑', 'duration': '5分钟', 'status': '未开始'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '话术大纲',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...outline.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: item['status'] == '已完成'
                      ? const Color(0xFF1a5f3c)
                      : Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: item['status'] == '已完成'
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : Text('${index + 1}', style: const TextStyle(fontSize: 12)),
                ),
              ),
              title: Text(item['title'] as String),
              subtitle: Text(item['duration'] as String),
              trailing: Text(
                item['status'] as String,
                style: TextStyle(
                  fontSize: 12,
                  color: item['status'] == '已完成'
                      ? const Color(0xFF1a5f3c)
                      : Colors.grey,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
