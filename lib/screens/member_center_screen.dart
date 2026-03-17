import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'document_download_screen.dart';
import 'commission_withdraw_screen.dart';

class MemberCenterScreen extends StatelessWidget {
  const MemberCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('会员中心')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.card_membership, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('请先登录查看会员权益'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: const Text('去登录'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1a5f3c), Color(0xFF2d7a4e), Color(0xFF3d9a5e)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 会员卡
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFFFFD700).withOpacity(0.3),
                              const Color(0xFFFFA500).withOpacity(0.3),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5), width: 1),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.diamond, color: Color(0xFFFFD700), size: 30),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.isMember ? '金卡会员' : '普通会员',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.isMember ? '尊享9折优惠 · 积分双倍' : '开通会员享受更多权益',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!user.isMember)
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFFD700),
                                  foregroundColor: Colors.black,
                                ),
                                child: const Text('升级'),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 积分与权益
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          title: '我的积分',
                          value: '${user.points}',
                          subtitle: '可兑换优惠券',
                          icon: Icons.stars,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          title: '当前折扣',
                          value: user.isMember ? '9折' : '无折扣',
                          subtitle: user.isMember ? '升级享8.5折' : '开通享9折',
                          icon: Icons.percent,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // 会员等级
                  const Text(
                    '会员等级',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  _LevelCard(
                    level: '银卡会员',
                    discount: '95折',
                    requirement: '累计消费满5000元',
                    isCurrent: user.memberLevel == 1,
                    isLocked: user.memberLevel < 1,
                  ),
                  const SizedBox(height: 12),
                  _LevelCard(
                    level: '金卡会员',
                    discount: '9折',
                    requirement: '累计消费满15000元',
                    isCurrent: user.memberLevel == 2,
                    isLocked: user.memberLevel < 2,
                  ),
                  const SizedBox(height: 12),
                  _LevelCard(
                    level: '钻石会员',
                    discount: '85折',
                    requirement: '累计消费满50000元',
                    isCurrent: user.memberLevel == 3,
                    isLocked: user.memberLevel < 3,
                  ),
                  
                  const SizedBox(height: 24),
                  const Text(
                    '会员权益',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  
                  // 权益列表
                  _BenefitItem(
                    icon: Icons.discount,
                    title: '专属折扣',
                    desc: '预订小院享受会员专属折扣价',
                  ),
                  _BenefitItem(
                    icon: Icons.stars,
                    title: '积分加速',
                    desc: '消费享双倍积分，积分可兑换优惠券',
                  ),
                  _BenefitItem(
                    icon: Icons.card_giftcard,
                    title: '生日礼包',
                    desc: '生日当月可领取专属优惠券礼包',
                  ),
                  _BenefitItem(
                    icon: Icons.support_agent,
                    title: '专属客服',
                    desc: '钻石会员享7x24小时专属客服',
                  ),
                  _BenefitItem(
                    icon: Icons.hotel,
                    title: '免费升级',
                    desc: '预订时有机会免费升级房型',
                  ),
                  _BenefitItem(
                    icon: Icons.file_download,
                    title: '文档下载',
                    desc: '会员专属推广资料、教程文档',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const DocumentDownloadScreen()),
                      );
                    },
                  ),
                  _BenefitItem(
                    icon: Icons.account_balance_wallet,
                    title: '佣金提现',
                    desc: '推广收益一键提现到微信',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CommissionWithdrawScreen()),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 4),
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey[500], fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final String level;
  final String discount;
  final String requirement;
  final bool isCurrent;
  final bool isLocked;

  const _LevelCard({
    required this.level,
    required this.discount,
    required this.requirement,
    this.isCurrent = false,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCurrent ? const Color(0xFF1a5f3c).withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? const Color(0xFF1a5f3c) : Colors.grey[200]!,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isLocked ? Colors.grey[200] : const Color(0xFFFFD700).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isLocked ? Icons.lock : Icons.diamond,
              color: isLocked ? Colors.grey : const Color(0xFFFFD700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      level,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isLocked ? Colors.grey : Colors.black,
                      ),
                    ),
                    if (isCurrent)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1a5f3c),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          '当前等级',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  requirement,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            discount,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isLocked ? Colors.grey : const Color(0xFFFF6B00),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final VoidCallback? onTap;

  const _BenefitItem({
    required this.icon,
    required this.title,
    required this.desc,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1a5f3c).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF1a5f3c)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (onTap != null) ...[
                        const Spacer(),
                        Icon(Icons.chevron_right, size: 18, color: Colors.grey[400]),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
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
