import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:provider/provider.dart';
import '../models/yard.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../providers/membership_provider.dart';
import 'booking_screen.dart';
import 'price_calendar_screen.dart';
import 'chat_screen.dart';

/// 详情页 V2 - Airbnb风格
class YardDetailScreenV2 extends StatefulWidget {
  final int yardId;

  const YardDetailScreenV2({super.key, required this.yardId});

  @override
  State<YardDetailScreenV2> createState() => _YardDetailScreenV2State();
}

class _YardDetailScreenV2State extends State<YardDetailScreenV2> {
  Yard? yard;
  List<String> images = [];
  List<RoomType> roomTypes = [];
  List<Review> reviews = [];
  bool isLoading = true;
  int currentImageIndex = 0;
  bool isFavorite = false;
  bool isMember = false;
  double memberPrice = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // 并行加载小院信息和会员状态
      final responses = await Future.wait([
        ApiService.get('/yards/${widget.yardId}'),
        ApiService.get('/user/membership').catchError((_) => {'is_member': false}),
      ]);
      
      final response = responses[0];
      final memberRes = responses[1];
      
      // 检查是否已收藏
      bool isFav = false;
      try {
        final favRes = await ApiService.get('/favorites');
        final favList = favRes['list'] as List? ?? [];
        isFav = favList.any((y) => y['id'] == widget.yardId);
      } catch (_) {}
      
      if (response['success']) {
        final basePrice = (response['data']['price_per_night'] ?? 0).toDouble();
        final member = memberRes['is_member'] ?? false;
        final discountRate = member ? (memberRes['membership']?['discount_rate'] ?? 0.90) : 1.0;
        
        setState(() {
          yard = Yard.fromJson(response['data']);
          // 正确处理图片列表：优先使用images，其次使用coverImage
          if (yard!.images != null && yard!.images!.isNotEmpty) {
            images = yard!.images!;
          } else if (yard!.coverImage != null && yard!.coverImage!.isNotEmpty) {
            images = [yard!.coverImage!];
          } else {
            images = [];
          }
          // 检查房型数据：优先使用room_types，其次使用rooms
          final roomData = response['data']['room_types'] ?? response['data']['rooms'];
          roomTypes = (roomData as List?)
              ?.map((e) => RoomType.fromJson(e))
              .toList() ?? [];
          reviews = (response['data']['reviews'] as List?)
              ?.map((e) => Review.fromJson(e))
              .toList() ?? [];
          isFavorite = isFav;
          isMember = member;
          memberPrice = member ? basePrice * discountRate : basePrice;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (yard == null) {
      return const Scaffold(
        body: Center(child: Text('小院不存在')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // 全屏图片轮播
          _buildFullScreenImages(),
          
          // 内容区域
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppTheme.radiusXXL),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBasicInfo(),
                  const SizedBox(height: 20),
                  _buildHostCard(),
                  const SizedBox(height: 20),
                  _buildPriceSection(),
                  const Divider(height: 40),
                  _buildCalendarButton(),
                  const Divider(height: 40),
                  _buildFacilities(),
                  const Divider(height: 40),
                  _buildRoomTypes(),
                  if (reviews.isNotEmpty) ...[
                    const Divider(height: 40),
                    _buildReviews(),
                  ],
                  const Divider(height: 40),
                  _buildDescription(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  /// 全屏图片轮播
  Widget _buildFullScreenImages() {
    return SliverAppBar(
      expandedHeight: MediaQuery.of(context).size.height * 0.45,
      pinned: true,
      backgroundColor: Colors.black,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_new_outlined, color: Colors.white),
        ),
      ),
      actions: [
        GestureDetector(
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.share_outlined, color: Colors.white),
          ),
        ),
        GestureDetector(
          onTap: _toggleFavorite,
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.white,
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            images.isNotEmpty
                ? CarouselSlider.builder(
                    itemCount: images.length,
                    options: CarouselOptions(
                      height: MediaQuery.of(context).size.height * 0.5,
                      viewportFraction: 1,
                      onPageChanged: (index, reason) {
                        setState(() => currentImageIndex = index);
                      },
                    ),
                    itemBuilder: (context, index, realIndex) {
                      return GestureDetector(
                        onTap: () => _showFullScreenGallery(index),
                        child: CachedNetworkImage(
                          imageUrl: images[index],
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: Colors.grey[300],
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.home_work, size: 60),
                          ),
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.home_work, size: 60),
                  ),
            // 图片计数
            Positioned(
              bottom: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.photo_library, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${currentImageIndex + 1}/${images.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 全屏画廊
  void _showFullScreenGallery(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullScreenGallery(
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  /// 基本信息（小程序风格）
  Widget _buildBasicInfo() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题 + 后缀
          Row(
            children: [
              Expanded(
                child: Text(
                  '${yard!.name} · 整院',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // 位置（小程序风格：无分隔符）
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  yard!.location?.replaceAll('·', '') ?? '未知位置',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // 评分
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 14, color: AppTheme.accentColor),
                    const SizedBox(width: 4),
                    Text(
                      '${yard!.rating}分',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${yard!.reviewCount}条评论',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // 标签（小程序风格）
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _buildInfoTag('独栋别墅', Icons.home_work_outlined),
              if (yard!.roomType != null)
                _buildInfoTag(yard!.roomType!, Icons.meeting_room_outlined),
              _buildInfoTag('可住${yard!.capacity}人', Icons.people_outline),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoTag(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryColor),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  /// 房东卡片（小程序风格）
  Widget _buildHostCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // 房东头像
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              shape: BoxShape.circle,
              image: yard!.ownerAvatar != null
                  ? DecorationImage(
                      image: NetworkImage(yard!.ownerAvatar!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: yard!.ownerAvatar == null
                ? const Icon(Icons.person, color: Colors.white, size: 24)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  yard!.ownerName ?? '房东',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '超赞房东',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          // 联系房东按钮
          GestureDetector(
            onTap: () {
              // 跳转到聊天页面
              if (yard!.ownerId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      sessionId: 0, // 新会话
                      targetId: yard!.ownerId!,
                      targetName: yard!.ownerName ?? '房东',
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('暂无法联系房东')),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.chat_bubble_outline, color: AppTheme.primaryColor, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  /// 价格区域
  Widget _buildPriceSection() {
    final displayPrice = isMember ? memberPrice : yard!.pricePerNight;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '¥${displayPrice.toInt()}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '/晚',
                      style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                if (!isMember && yard!.originalPrice > yard!.pricePerNight)
                  Text(
                    '原价¥${yard!.originalPrice.toInt()}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textTertiary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ),
          if (isMember)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1a5f3c), Color(0xFF2E7D32)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.card_membership, size: 14, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    '会员¥${memberPrice.toInt()}',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            )
          else
            GestureDetector(
              onTap: () {
                // 跳转推荐官页面
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B00),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      '开通会员享9折',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 价格日历入口
  Widget _buildCalendarButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PriceCalendarScreen(
              yardId: yard!.id,
              yardName: yard!.name,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_month_outlined, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                '查看价格日历',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  /// 设施（小程序风格）
  Widget _buildFacilities() {
    final facilities = yard!.facilities ?? [];
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '特色设施',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (facilities.isEmpty)
            const Text('暂无设施信息', style: TextStyle(color: AppTheme.textSecondary))
          else
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              childAspectRatio: 1,
              children: facilities.take(8).map((f) => _buildFacilityItem(f)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildFacilityItem(String name) {
    final iconMap = {
      'WiFi': Icons.wifi,
      'wifi': Icons.wifi,
      '空调': Icons.ac_unit,
      '停车场': Icons.local_parking,
      '免费停车': Icons.local_parking,
      '厨房': Icons.kitchen,
      '洗衣机': Icons.local_laundry_service,
      '电视': Icons.tv,
      '冰箱': Icons.kitchen,
      '24小时热水': Icons.hot_tub,
      '热水': Icons.hot_tub,
      '智能门锁': Icons.lock,
    };
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            iconMap[name] ?? Icons.check_circle_outline,
            size: 22,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: const TextStyle(fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// 房型
  Widget _buildRoomTypes() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '房型选择',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (roomTypes.isEmpty)
            const Text('暂无房型信息', style: TextStyle(color: AppTheme.textSecondary))
          else
            ...roomTypes.map((room) => _buildRoomCard(room)),
        ],
      ),
    );
  }

  Widget _buildRoomCard(RoomType room) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.borderColor),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('可住${room.capacity}人', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '¥${room.price.toInt()}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.accentColor),
              ),
              Text('/晚', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }

  /// 评价
  Widget _buildReviews() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star, color: AppTheme.accentColor, size: 20),
              const SizedBox(width: 4),
              Text(
                '${yard!.rating}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(
                ' (${reviews.length} 条评价)',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...reviews.take(3).map((review) => _buildReviewItem(review)),
        ],
      ),
    );
  }

  Widget _buildReviewItem(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(color: AppTheme.primaryLight, shape: BoxShape.circle),
                child: const Icon(Icons.person, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.nickname ?? '匿名用户',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: List.generate(
                      5,
                      (i) => Icon(
                        Icons.star,
                        size: 12,
                        color: i < review.rating ? Colors.amber : Colors.grey[300],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.content ?? '好评！', style: TextStyle(fontSize: 14, color: Colors.grey[700])),
        ],
      ),
    );
  }

  /// 描述
  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '小院介绍',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            yard!.description ?? '暂无详细介绍',
            style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.6),
          ),
        ],
      ),
    );
  }

  /// 底部悬浮预订栏
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // 收藏按钮
            GestureDetector(
              onTap: _toggleFavorite,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isFavorite ? Colors.red.withOpacity(0.1) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey[600],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '¥${isMember ? memberPrice.toInt() : yard!.pricePerNight.toInt()}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentColor,
                      ),
                    ),
                    const Text(' /晚', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                  ],
                ),
                if (isMember)
                  Text(
                    '会员已享9折',
                    style: const TextStyle(fontSize: 12, color: AppTheme.primaryColor),
                  )
                else
                  GestureDetector(
                    onTap: () {
                      // 跳转推荐官页面
                    },
                    child: Text(
                      '开通会员享9折',
                      style: TextStyle(fontSize: 12, color: Colors.orange[700], fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (yard != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingScreen(yard: yard!),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                ),
                child: const Text(
                  '立即预订',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 切换收藏状态
  Future<void> _toggleFavorite() async {
    try {
      if (isFavorite) {
        await ApiService.delete('/favorites/${yard!.id}');
      } else {
        await ApiService.post('/favorites', body: {'yard_id': yard!.id});
      }
      setState(() => isFavorite = !isFavorite);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isFavorite ? '已收藏' : '已取消收藏')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('操作失败：$e')),
        );
      }
    }
  }
}

/// 全屏画廊
class _FullScreenGallery extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _FullScreenGallery({required this.images, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              return InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: widget.images[index],
                  fit: BoxFit.contain,
                ),
              );
            },
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: widget.images.asMap().entries.map((entry) {
                return Container(
                  width: _currentIndex == entry.key ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: _currentIndex == entry.key ? Colors.white : Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
