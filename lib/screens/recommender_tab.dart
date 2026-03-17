import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../utils/page_transitions.dart';
import 'anchor_list_screen.dart';
import 'recommender_benefits_screen.dart';

/// 小院达人页面 - 包含主播列表和会员权益
class RecommenderTab extends StatefulWidget {
  const RecommenderTab({super.key});

  @override
  State<RecommenderTab> createState() => _RecommenderTabState();
}

class _RecommenderTabState extends State<RecommenderTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
        title: const Text('小院达人', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: AppTheme.accentColor,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: '三农主播'),
            Tab(text: '会员权益'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 三农主播页面
          const AnchorListScreen(),
          // 会员权益页面
          const _RecommenderPage(),
        ],
      ),
    );
  }
}

/// 会员权益页面
class _RecommenderPage extends StatelessWidget {
  const _RecommenderPage();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 成为推荐官横幅
          _buildBecomeRecommenderCard(context),
          
          const SizedBox(height: 20),
          
          // 推荐官权益
          const Text(
            '推荐官权益',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          
          // 权益卡片
          _buildBenefitCard(
            icon: Icons.card_giftcard,
            title: '购物金返还',
            desc: '入会即返等额购物金，无门槛使用',
            color: AppTheme.primaryColor,
          ),
          const SizedBox(height: 12),
          _buildBenefitCard(
            icon: Icons.holiday_village,
            title: '小院换住',
            desc: '全国小院免费换住2-3个月',
            color: AppTheme.accentColor,
          ),
          const SizedBox(height: 12),
          _buildBenefitCard(
            icon: Icons.attach_money,
            title: '直播带货',
            desc: '佣金分成最高40%，月入过万不是梦',
            color: const Color(0xFF4CAF50),
          ),
          const SizedBox(height: 12),
          _buildBenefitCard(
            icon: Icons.live_tv,
            title: '直播补贴',
            desc: '每月最高1200元直播补贴',
            color: const Color(0xFFFF9800),
          ),
          
          const SizedBox(height: 24),
          
          // 会员套餐
          const Text(
            '选择会员套餐',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          
          // 半年会员
          _buildMembershipCard(
            title: '半年会员',
            price: 3000,
            period: '半年',
            color: const Color(0xFF8B7355),
            benefits: ['3000购物金', '小院换住2个月', '佣金10-30%', '直播补贴50元/品'],
            isPopular: false,
          ),
          const SizedBox(height: 12),
          // 全年会员
          _buildMembershipCard(
            title: '全年会员',
            price: 5000,
            period: '1年',
            color: const Color(0xFFB8860B),
            benefits: ['5000购物金', '小院换住3个月', '佣金10-40%', 'AI智能体', '直播补贴60元/品'],
            isPopular: true,
          ),
          
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildBecomeRecommenderCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          FadeUpPageRoute(page: const RecommenderBenefitsScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8B1E3F), Color(0xFF6B1630)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.workspace_premium,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '成为推荐官',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '开启直播带货之旅',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.chevron_right,
                  color: Colors.white70,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '查看详情',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitCard({
    required IconData icon,
    required String title,
    required String desc,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembershipCard({
    required String title,
    required int price,
    required String period,
    required Color color,
    required List<String> benefits,
    required bool isPopular,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isPopular ? Border.all(color: color, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPopular)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '推荐',
                style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                '¥$price',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            period,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: benefits.map((benefit) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, size: 16, color: color),
                  const SizedBox(width: 6),
                  Text(
                    benefit,
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ],
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Text('立即开通'),
            ),
          ),
        ],
      ),
    );
  }
}
