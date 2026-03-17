import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/theme.dart';
import '../utils/page_transitions.dart';

/// 主播列表数据
class Anchor {
  final int id;
  final String name;
  final String avatar;
  final String bio;
  final String location;
  final int followers;
  final String platform;
  final List<String> specialties;

  Anchor({
    required this.id,
    required this.name,
    required this.avatar,
    required this.bio,
    required this.location,
    required this.followers,
    required this.platform,
    required this.specialties,
  });
}

// 模拟主播数据
final List<Anchor> anchorList = [
  Anchor(
    id: 1,
    name: '乡村小妹',
    avatar: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200',
    bio: '原生态乡村生活记录者，专注三农产品推广，帮助农户带货5年经验',
    location: '四川·成都',
    followers: 85,
    platform: '抖音',
    specialties: ['土特产', '水果', '干货'],
  ),
  Anchor(
    id: 2,
    name: '农人老王',
    avatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
    bio: '退伍军人转型三农主播，带货家乡农产品，月GMV破百万',
    location: '云南·昆明',
    followers: 120,
    platform: '快手',
    specialties: ['茶叶', '山货', '腌制品'],
  ),
  Anchor(
    id: 3,
    name: '田园诗诗',
    avatar: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
    bio: '记录乡村美好生活，分享地道农产品，粉丝粘性超高',
    location: '浙江·杭州',
    followers: 65,
    platform: '视频号',
    specialties: ['茶叶', '手工', '美食'],
  ),
  Anchor(
    id: 4,
    name: '山货阿哥',
    avatar: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200',
    bio: '深山里的味道，寻找原生态农产品，让山货走出大山',
    location: '贵州·贵阳',
    followers: 45,
    platform: '抖音',
    specialties: ['野生菌', '腊肉', '干货'],
  ),
  Anchor(
    id: 5,
    name: '海边小渔',
    avatar: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200',
    bio: '海边长大，海产品带货主播，专注海鲜干货和新鲜海产',
    location: '福建·厦门',
    followers: 78,
    platform: '快手',
    specialties: ['海鲜', '干货', '水产'],
  ),
  Anchor(
    id: 6,
    name: '草原额吉',
    avatar: 'https://images.unsplash.com/photo-1489424731084-a5d8b219a5bb?w=200',
    bio: '草原女儿推荐草原好物，奶制品和牛羊肉品质保证',
    location: '内蒙古·呼伦贝尔',
    followers: 56,
    platform: '抖音',
    specialties: ['奶制品', '牛羊肉', '草原特产'],
  ),
  Anchor(
    id: 7,
    name: '茶山阿妹',
    avatar: 'https://images.unsplash.com/photo-1519014816548-bf5fe059e98b?w=200',
    bio: '茶农女儿自家茶园，专注高山茶叶推广，品质至上',
    location: '福建·武夷山',
    followers: 92,
    platform: '视频号',
    specialties: ['岩茶', '红茶', '白茶'],
  ),
  Anchor(
    id: 8,
    name: '秦岭老农',
    avatar: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200',
    bio: '秦岭深山老农，采集山间珍宝，分享大山里的味道',
    location: '陕西·西安',
    followers: 38,
    platform: '快手',
    specialties: ['山货', '中药材', '野味'],
  ),
  Anchor(
    id: 9,
    name: '桂林阿姐',
    avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
    bio: '桂林山水间成长的主播，推荐桂林特色农产品',
    location: '广西·桂林',
    followers: 52,
    platform: '抖音',
    specialties: ['桂林米粉', '特产', '水果'],
  ),
  Anchor(
    id: 10,
    name: '东北小胖',
    avatar: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200',
    bio: '东北大汉推荐东北好物，人实在货实在',
    location: '吉林·长春',
    followers: 68,
    platform: '快手',
    specialties: ['大米', '木耳', '人参'],
  ),
];

/// 主播列表页面
class AnchorListScreen extends StatelessWidget {
  const AnchorListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('三农主播', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: anchorList.length,
        itemBuilder: (context, index) {
          return _AnchorCard(anchor: anchorList[index]);
        },
      ),
    );
  }
}

class _AnchorCard extends StatelessWidget {
  final Anchor anchor;

  const _AnchorCard({required this.anchor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          FadeUpPageRoute(page: AnchorDetailScreen(anchor: anchor)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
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
            // 头像
            Stack(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: CachedNetworkImageProvider(anchor.avatar),
                  onBackgroundImageError: (_, __) {},
                  backgroundColor: Colors.grey[200],
                ),
                // 平台标识
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getPlatformColor(anchor.platform),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      anchor.platform,
                      style: const TextStyle(
                        fontSize: 8,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            // 信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        anchor.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.verified, size: 16, color: AppTheme.accentColor),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 12, color: AppTheme.textTertiary),
                      const SizedBox(width: 2),
                      Text(
                        anchor.location,
                        style: TextStyle(fontSize: 12, color: AppTheme.textTertiary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // 专长标签
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: anchor.specialties.take(3).map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(fontSize: 10, color: AppTheme.primaryColor),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            // 粉丝数
            Column(
              children: [
                Text(
                  '${anchor.followers}万',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  '粉丝',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textTertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: AppTheme.textTertiary),
          ],
        ),
      ),
    );
  }

  Color _getPlatformColor(String platform) {
    switch (platform) {
      case '抖音':
        return const Color(0xFF000000);
      case '快手':
        return const Color(0xFFFF0000);
      case '视频号':
        return const Color(0xFF07C160);
      default:
        return AppTheme.primaryColor;
    }
  }
}

/// 主播详情页面
class AnchorDetailScreen extends StatelessWidget {
  final Anchor anchor;

  const AnchorDetailScreen({super.key, required this.anchor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 头部Banner
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF8B1E3F), Color(0xFF6B1630)],
                ),
              ),
              child: Column(
                children: [
                  // 头像
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundImage: CachedNetworkImageProvider(anchor.avatar),
                        backgroundColor: Colors.white,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getPlatformColor(anchor.platform),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            anchor.platform,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // 名字
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        anchor.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.verified, size: 22, color: AppTheme.accentColor),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // 位置
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text(
                        anchor.location,
                        style: const TextStyle(fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 粉丝数据
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatColumn('${anchor.followers}', '粉丝(万)'),
                        Container(width: 1, height: 30, color: Colors.white24),
                        _buildStatColumn('${anchor.specialties.length}', '擅长品类'),
                        Container(width: 1, height: 30, color: Colors.white24),
                        _buildStatColumn('5年+', '带货经验'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 主播简介
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '主播简介',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      anchor.bio,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 擅长品类
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '擅长品类',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: anchor.specialties.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          
          // 联系合作
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '联系合作',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.chat_bubble_outline, color: AppTheme.primaryColor),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                '添加微信咨询合作',
                                style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Text('联系'),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Icon(Icons.phone_outlined, color: AppTheme.primaryColor),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                '电话咨询',
                                style: TextStyle(fontSize: 14, color: AppTheme.textPrimary),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primaryColor,
                                side: const BorderSide(color: AppTheme.primaryColor),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Text('拨打'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // 底部留白
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Color _getPlatformColor(String platform) {
    switch (platform) {
      case '抖音':
        return const Color(0xFF000000);
      case '快手':
        return const Color(0xFFFF0000);
      case '视频号':
        return const Color(0xFF07C160);
      default:
        return AppTheme.primaryColor;
    }
  }
}
