import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import 'legal_docs_screen.dart';
import 'login_screen.dart';

/// 个人中心 - 会员/分销/社群
class ProfileTabV2 extends StatelessWidget {
  const ProfileTabV2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 用户信息头部
          SliverToBoxAdapter(child: _buildHeader(context)),
          // 会员权益卡片
          SliverToBoxAdapter(child: _buildMemberCard(context)),
          // 订单管理
          SliverToBoxAdapter(child: _buildOrderSection()),
          // 资产工具
          SliverToBoxAdapter(child: _buildAssetSection()),
          // 分销中心
          SliverToBoxAdapter(child: _buildDistributionSection()),
          // 社群功能
          SliverToBoxAdapter(child: _buildCommunitySection()),
          // 更多功能
          SliverToBoxAdapter(child: _buildMoreSection(context)),
          // 底部
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  // 用户头部
  Widget _buildHeader(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final isLoggedIn = auth.isLoggedIn;
        final user = auth.user;
        
        return GestureDetector(
          onTap: () {
            if (!isLoggedIn) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            }
          },
          child: Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF8B1E3F), Color(0xFF6B1630)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFC9A962), width: 2),
                  ),
                  child: user != null
                      ? ClipOval(
                          child: user.avatar != null
                              ? Image.network(user.avatar!, fit: BoxFit.cover)
                              : const Icon(Icons.account_circle, size: 32, color: Color(0xFF8B1E3F)),
                        )
                      : const Icon(Icons.account_circle, size: 32, color: Color(0xFF8B1E3F)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isLoggedIn ? (user?.nickname ?? '用户') : '未登录',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC9A962),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isLoggedIn ? (user?.isMember == true ? '会员用户' : '普通用户') : '点击登录',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B1630),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.settings, color: Colors.white70),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 会员权益卡片
  Widget _buildMemberCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8B1E3F), Color(0xFF6B1630)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFC9A962),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'VIP',
                  style: TextStyle(
                    color: Color(0xFF6B1630),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '伴隐会员',
                style: TextStyle(
                  color: Color(0xFFC9A962),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Text(
                '立即开通 >',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMemberBenefit('换住免费', Icons.villa),
              _buildMemberBenefit('商城9折', Icons.local_offer),
              _buildMemberBenefit('直播分佣', Icons.videocam),
              _buildMemberBenefit('推广奖励', Icons.card_giftcard),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _showMemberPurchaseDialog(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFC9A962),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '¥5000 开通年卡',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF2C1810),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberBenefit(String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFC9A962), size: 22),
        const SizedBox(height: 6),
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

  // 会员购买弹窗 - 先显示权益
  void _showMemberPurchaseDialog(BuildContext context) {
    bool agreedToTerms = false; // 本地变量
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // 标题
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        '会员权益',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            
            // 权益内容
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBenefitSection('🎁 会员专属权益', [
                      {'icon': Icons.home, 'title': '换住免费', 'desc': '全年无限次换住全国小院'},
                      {'icon': Icons.local_offer, 'title': '商城9折', 'desc': '全场商品享9折优惠'},
                      {'icon': Icons.live_tv, 'title': '直播分佣', 'desc': '直播购物享专属佣金'},
                      {'icon': Icons.card_giftcard, 'title': '推广奖励', 'desc': '推荐用户享现金奖励'},
                    ]),
                    const SizedBox(height: 20),
                    _buildBenefitSection('💎 升级权益', [
                      {'icon': Icons.star, 'title': '专属客服', 'desc': '1对1专属客服服务'},
                      {'icon': Icons.vpn_key, 'title': '优先预订', 'desc': '热门小院优先预订权'},
                      {'icon': Icons.card_membership, 'title': '会员日活动', 'desc': '每月会员日专属优惠'},
                    ]),
                    const SizedBox(height: 20),
                    _buildBenefitSection('📋 使用规则', [
                      {'icon': Icons.calendar_today, 'title': '有效期', 'desc': '年卡有效期365天'},
                      {'icon': Icons.swap_horiz, 'title': '换住规则', 'desc': '需提前7天预约，节假日除外'},
                      {'icon': Icons.money_off, 'title': '退款政策', 'desc': '未使用随时可退'},
                    ]),
                  ],
                ),
              ),
            ),
            
            // 购买按钮
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
              ),
              child: Column(
                children: [
                  // 协议勾选
                  StatefulBuilder(
                    builder: (context, setState) {
                      return Row(
                        children: [
                          Checkbox(
                            value: agreedToTerms,
                            activeColor: AppTheme.primaryColor,
                            onChanged: (value) {
                              setState(() {
                                agreedToTerms = value ?? false;
                              });
                            },
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LegalDocsScreen()),
                                );
                              },
                              child: const Text(
                                '我已阅读并同意《会员服务协议》和《退款政策》',
                                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPurchaseButton(context, '半年卡', '¥3000'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPurchaseButton(context, '年卡', '¥5000', isRecommended: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: _buildPurchaseButton(context, '永久会员', '¥9800', isFullWidth: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitSection(String title, List<Map<String, dynamic>> benefits) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF8B1E3F),
          ),
        ),
        const SizedBox(height: 12),
        ...benefits.map((b) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF8B1E3F).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(b['icon'], color: const Color(0xFF8B1E3F), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b['title'],
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    Text(
                      b['desc'],
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildPurchaseButton(BuildContext context, String title, String price, {bool isRecommended = false, bool isFullWidth = false}) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('购买 $title 功能开发中...')),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isRecommended ? const Color(0xFF8B1E3A) : (isFullWidth ? const Color(0xFF6B1630) : Colors.white),
          border: isRecommended || isFullWidth ? null : Border.all(color: const Color(0xFF8B1E3A)),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isRecommended || isFullWidth ? Colors.white : const Color(0xFF8B1E3A),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              price,
              style: TextStyle(
                color: isRecommended || isFullWidth ? Colors.white : const Color(0xFF8B1E3A),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberOption(
    BuildContext context, {
    required String title,
    required String price,
    required String desc,
    required bool isRecommended,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('购买 $title 功能开发中...')),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isRecommended ? const Color(0xFFC41E3A) : const Color(0xFFEEEEEE),
            width: isRecommended ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isRecommended) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC41E3A),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '推荐',
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isRecommended ? const Color(0xFFC41E3A) : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 订单管理
  Widget _buildOrderSection() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                '我的订单',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: Row(
                  children: [
                    Text('全部订单', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                    Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey[400]),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildOrderItem(Icons.payment, '待付款', () {}),
              _buildOrderItem(Icons.inventory, '待发货', () {}),
              _buildOrderItem(Icons.local_shipping, '待收货', () {}),
              _buildOrderItem(Icons.task_alt, '已完成', () {}),
              _buildOrderItem(Icons.history, '退款/售后', () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Icon(icon, size: 26, color: AppTheme.primaryColor),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Text('2', style: TextStyle(color: Colors.white, fontSize: 10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  // 资产工具
  Widget _buildAssetSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('我的资产', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: Text('查看全部 >', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildAssetItem('¥1280', '余额', () {}),
              _buildAssetItem('500', '购物金', () {}),
              _buildAssetItem('12', '优惠券', () {}),
              _buildAssetItem('88', '积分', () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAssetItem(String value, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8B1E3F),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  // 分销中心
  Widget _buildDistributionSection() {
    return Container(
      margin: const EdgeInsets.all(12),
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
                  color: const Color(0xFF9C27B0),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '推荐官',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              const Text('分销中心', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF9C27B0)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '立即加入',
                  style: TextStyle(color: Color(0xFF9C27B0), fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDistItem('¥2568', '累计佣金', () {}),
              _buildDistItem('128', '推广订单', () {}),
              _buildDistItem('36', '下级用户', () {}),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildDistBtn('推广链接', Icons.link)),
              const SizedBox(width: 12),
              Expanded(child: _buildDistBtn('邀请海报', Icons.qr_code)),
              const SizedBox(width: 12),
              Expanded(child: _buildDistBtn('提现', Icons.account_balance_wallet)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDistItem(String value, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF9C27B0))),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildDistBtn(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF9C27B0).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF9C27B0)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF9C27B0))),
        ],
      ),
    );
  }

  // 社群功能
  Widget _buildCommunitySection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('我的社群', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCommunityItem(Icons.edit_note, '我的笔记', () {}),
              _buildCommunityItem(Icons.bookmark, '我的收藏', () {}),
              _buildCommunityItem(Icons.group, '关注/粉丝', () {}),
              _buildCommunityItem(Icons.schedule, '历史记录', () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 22),
          ),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  // 更多功能
  Widget _buildMoreSection(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final user = auth.user;
        final isAdmin = user?.userType == 'admin';
        final isOwner = user?.userType == 'owner' || user?.isOwner == true;
        
        final items = [
          {'icon': Icons.location_on, 'title': '收货地址'},
          {'icon': Icons.credit_card, 'title': '支付方式'},
          {'icon': Icons.notifications, 'title': '消息通知'},
          {'icon': Icons.description, 'title': '法律文档', 'isLaw': true},
          {'icon': Icons.help, 'title': '帮助中心'},
          {'icon': Icons.info, 'title': '关于我们'},
          {'icon': Icons.headset_mic, 'title': '联系客服'},
        ];

        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('更多功能', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              // 管理后台入口（仅管理员可见）
              if (isAdmin)
                InkWell(
                  onTap: () => Navigator.pushNamed(context, '/admin'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.admin_panel_settings, size: 22, color: Colors.red[400]),
                        const SizedBox(width: 12),
                        const Text('管理后台', style: TextStyle(fontSize: 14, color: Colors.red)),
                        const Spacer(),
                        Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
                      ],
                    ),
                  ),
                ),
              
              // 商户后台入口（仅商户可见）
              if (isOwner)
                InkWell(
                  onTap: () => Navigator.pushNamed(context, '/owner'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.store, size: 22, color: Colors.green[600]),
                        const SizedBox(width: 12),
                        const Text('商户后台', style: TextStyle(fontSize: 14, color: Colors.green)),
                        const Spacer(),
                        Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
                      ],
                    ),
                  ),
                ),
              
              ...items.map((item) => _buildMoreItem(context, item['icon'] as IconData, item['title'] as String)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMoreItem(BuildContext context, IconData icon, String title) {
    return InkWell(
      onTap: () {
        if (title == '法律文档') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LegalDocsScreen()),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: Colors.grey[600]),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontSize: 14)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
