import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../models/yard.dart';
import '../services/api_service.dart';
import 'booking_screen.dart';

class YardDetailScreen extends StatefulWidget {
  final int yardId;

  const YardDetailScreen({super.key, required this.yardId});

  @override
  State<YardDetailScreen> createState() => _YardDetailScreenState();
}

class _YardDetailScreenState extends State<YardDetailScreen> {
  Yard? yard;
  List<String> images = [];
  List<RoomType> roomTypes = [];
  List<Review> reviews = [];
  bool isLoading = true;
  int currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final response = await ApiService.get('/yards/${widget.yardId}');
      if (response['success']) {
        setState(() {
          yard = Yard.fromJson(response['data']);
          images = [yard!.coverImage ?? ''];
          roomTypes = (response['data']['room_types'] as List?)
              ?.map((e) => RoomType.fromJson(e))
              .toList() ?? [];
          reviews = (response['data']['reviews'] as List?)
              ?.map((e) => Review.fromJson(e))
              .toList() ?? [];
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
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (yard == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('小院不存在')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildImageHeader(),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBasicInfo(),
                const Divider(height: 32),
                _buildFacilities(),
                const Divider(height: 32),
                _buildRoomTypes(),
                if (reviews.isNotEmpty) ...[
                  const Divider(height: 32),
                  _buildReviews(),
                ],
                const Divider(height: 32),
                _buildDescription(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildImageHeader() {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CarouselSlider(
              options: CarouselOptions(
                height: 280,
                viewportFraction: 1.0,
                onPageChanged: (index, _) {
                  setState(() => currentImageIndex = index);
                },
              ),
              items: images.map((img) {
                return CachedNetworkImage(
                  imageUrl: img,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (_, __) => Container(color: Colors.grey[200]),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, size: 50, color: Colors.grey),
                  ),
                );
              }).toList(),
            ),
            Positioned(
              bottom: 16,
              child: AnimatedSmoothIndicator(
                activeIndex: currentImageIndex,
                count: images.length,
                effect: const WormEffect(
                  dotWidth: 8,
                  dotHeight: 8,
                  activeDotColor: Colors.white,
                  dotColor: Colors.white54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  yard!.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1a5f3c).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Color(0xFF1a5f3c)),
                    const SizedBox(width: 4),
                    Text(
                      yard!.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1a5f3c),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 18, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  yard!.address ?? yard!.location ?? '',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.home_work_outlined, size: 18, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                yard!.area ?? '面积未知',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(width: 16),
              Icon(Icons.people_outline, size: 18, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                '可住${yard!.capacity}人',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (yard!.tags != null && yard!.tags!.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: yard!.tags!.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildFacilities() {
    if (yard!.facilities == null || yard!.facilities!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '小院设施',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: yard!.facilities!.map((facility) {
              IconData icon;
              switch (facility) {
                case '免费WiFi':
                  icon = Icons.wifi;
                  break;
                case '停车场':
                  icon = Icons.local_parking;
                  break;
                case '厨房':
                  icon = Icons.kitchen;
                  break;
                case '空调':
                  icon = Icons.ac_unit;
                  break;
                case '地暖':
                  icon = Icons.thermostat;
                  break;
                case '私汤泡池':
                  icon = Icons.hot_tub;
                  break;
                case '海景露台':
                  icon = Icons.balcony;
                  break;
                default:
                  icon = Icons.check_circle_outline;
              }
              return SizedBox(
                width: 80,
                child: Column(
                  children: [
                    Icon(icon, size: 28, color: const Color(0xFF1a5f3c)),
                    const SizedBox(height: 8),
                    Text(
                      facility,
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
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
            _buildDefaultRoomType()
          else
            Column(
              children: roomTypes.map((room) => _buildRoomCard(room)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildDefaultRoomType() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '标准房',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  '可住${yard!.capacity}人 · 整租',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '¥',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFFFF6B00),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${yard!.pricePerNight.toInt()}',
                style: const TextStyle(
                  fontSize: 24,
                  color: Color(0xFFFF6B00),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(RoomType room) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  '${room.bedType ?? '大床'} · 可住${room.capacity}人',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (room.memberPrice > 0 && room.memberPrice < room.price)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B00),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '会员价',
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              Text(
                '¥${room.price.toInt()}',
                style: const TextStyle(
                  fontSize: 24,
                  color: Color(0xFFFF6B00),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviews() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '住客评价',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('查看全部'),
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
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF1a5f3c).withOpacity(0.1),
                child: Text(
                  (review.nickname ?? '匿')[0],
                  style: const TextStyle(
                    color: Color(0xFF1a5f3c),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.nickname ?? '匿名用户',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Row(
                      children: List.generate(
                        review.rating,
                        (i) => const Icon(Icons.star, size: 14, color: Colors.amber),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (review.content != null && review.content!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              review.content!,
              style: TextStyle(color: Colors.grey[700], height: 1.5),
            ),
          ],
        ],
      ),
    );
  }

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
            yard!.description ?? '暂无介绍',
            style: TextStyle(
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (yard!.memberPrice > 0 && yard!.memberPrice < yard!.pricePerNight)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B00),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '会员价',
                          style: TextStyle(fontSize: 10, color: Colors.white),
                        ),
                      ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    if (yard!.originalPrice > yard!.pricePerNight)
                      Text(
                        '¥${yard!.originalPrice.toInt()}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    const SizedBox(width: 8),
                    const Text(
                      '¥',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFFFF6B00),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${yard!.pricePerNight.toInt()}',
                      style: const TextStyle(
                        fontSize: 26,
                        color: Color(0xFFFF6B00),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      '/晚',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BookingScreen(yard: yard!),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1a5f3c),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                '立即预订',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
