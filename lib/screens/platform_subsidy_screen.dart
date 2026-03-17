import 'package:flutter/material.dart';

/// 平台补贴中心
/// 推荐官可领取的额外补贴和奖励
class PlatformSubsidyScreen extends StatefulWidget {
  const PlatformSubsidyScreen({super.key});

  @override
  State<PlatformSubsidyScreen> createState() => _PlatformSubsidyScreenState();
}

class _PlatformSubsidyScreenState extends State<PlatformSubsidyScreen> {
  // 补贴数据
  final List<Map<String, dynamic>> _newbieSubsidies = [
    {
      'title': '新人大礼包',
      'subtitle': '首次入驻平台',
      'amount': 200.0,
      'icon': Icons.card_giftcard,
      'color': const Color(0xFFFF6B00),
      'isClaimed': false,
    },
    {
      'title': '首单补贴',
      'subtitle': '完成首笔直播带货',
      'amount': 100.0,
      'icon': Icons.shopping_bag,
      'color': const Color(0xFF1a5f3c),
      'isClaimed': false,
    },
    {
      'title': '首住补贴',
      'subtitle': '完成首次小院入住',
      'amount': 150.0,
      'icon': Icons.hotel,
      'color': const Color(0xFF1677FF),
      'isClaimed': true,
    },
  ];

  final List<Map<String, dynamic>> _activeSubsidies = [
    {
      'title': '每日签到',
      'subtitle': '连续签到7天',
      'amount': 50.0,
      'icon': Icons.calendar_today,
      'color': const Color(0xFFFF6B00),
      'isClaimed': false,
      'progress': 5,
      'total': 7,
    },
    {
      'title': '直播时长奖',
      'subtitle': '本月直播满10小时',
      'amount': 300.0,
      'icon': Icons.videocam,
      'color': const Color(0xFF1a5f3c),
      'isClaimed': false,
      'progress': 6.5,
      'total': 10,
    },
    {
      'title': '带货新人王',
      'subtitle': '月销售额满5000元',
      'amount': 500.0,
      'icon': Icons.emoji_events,
      'color': const Color(0xFFFFD700),
      'isClaimed': false,
      'progress': 3280,
      'total': 5000,
    },
    {
      'title': '邀请达人',
      'subtitle': '邀请3位新推荐官',
      'amount': 600.0,
      'icon': Icons.people,
      'color': const Color(0xFF1677FF),
      'isClaimed': false,
      'progress': 1,
      'total': 3,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('平台补贴'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 总补贴金额卡片
            _buildTotalCard(),
            
            // 新人专属
            _buildSection(
              title: '新人专属',
              subtitle: '限时福利，先到先得',
              children: _newbieSubsidies.map((s) => _buildSubsidyCard(s, isProgress: false)).toList(),
            ),
            
            // 活跃奖励
            _buildSection(
              title: '活跃奖励',
              subtitle: '完成任务领取补贴',
              children: _activeSubsidies.map((s) => _buildSubsidyCard(s, isProgress: true)).toList(),
            ),
            
            // 补贴规则
            _buildRulesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF6B00), Color(0xFFFF8C00)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B00).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            '本月已获得补贴',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '¥ 850.00',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('可领取', '¥350'),
              Container(width: 1, height: 40, color: Colors.white30),
              _buildStatItem('待完成', '¥1,200'),
              Container(width: 1, height: 40, color: Colors.white30),
              _buildStatItem('已领取', '¥500'),
            ],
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
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B00).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFFF6B00),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSubsidyCard(Map<String, dynamic> subsidy, {required bool isProgress}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: (subsidy['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              subsidy['icon'] as IconData,
              color: subsidy['color'] as Color,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subsidy['title'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subsidy['subtitle'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                if (isProgress) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (subsidy['progress'] as num) /
                                (subsidy['total'] as num),
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation(
                              const Color(0xFF1a5f3c),
                            ),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${subsidy['progress']}/${subsidy['total']}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+¥${(subsidy['amount'] as double).toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B00),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 32,
                child: ElevatedButton(
                  onPressed: subsidy['isClaimed'] == true
                      ? null
                      : () => _claimSubsidy(subsidy),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: subsidy['isClaimed'] == true
                        ? Colors.grey[300]
                        : const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    subsidy['isClaimed'] == true ? '已领取' : '领取',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRulesSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '补贴规则说明',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _buildRuleItem('1', '补贴金额将直接发放至您的账户余额'),
          _buildRuleItem('2', '每月月底前发放上月累计补贴'),
          _buildRuleItem('3', '同一任务只能领取一次补贴'),
          _buildRuleItem('4', '违规操作将取消补贴资格'),
          _buildRuleItem('5', '最终解释权归平台所有'),
        ],
      ),
    );
  }

  Widget _buildRuleItem(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF1a5f3c),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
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

  void _claimSubsidy(Map<String, dynamic> subsidy) {
    setState(() {
      subsidy['isClaimed'] = true;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('成功领取 ¥${subsidy['amount']} 补贴'),
        backgroundColor: const Color(0xFF1a5f3c),
      ),
    );
  }
}
