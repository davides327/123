import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/yards_provider.dart';
import '../models/yard.dart';
import '../services/api_service.dart';
import '../utils/page_transitions.dart';
import 'login_screen.dart';
import 'yard_detail_screen_v2.dart';

/// 自由换住页面
class FreeStayScreen extends StatefulWidget {
  const FreeStayScreen({super.key});

  @override
  State<FreeStayScreen> createState() => _FreeStayScreenState();
}

class _FreeStayScreenState extends State<FreeStayScreen> {
  String _selectedLocation = '全部';
  List<Yard> _filteredYards = [];
  bool _isLoading = true;

  final List<String> _locations = ['全部', '浙江', '四川', '安徽', '云南', '福建', '西藏', '贵州'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);
    try {
      // 获取可换住小院
      final res = await ApiService.get('/yards/exchangeable');
      if (res['success']) {
        final list = res['list'] ?? res['yards'] ?? [];
        final yards = list.map((e) => Yard.fromJson(e)).toList();
        setState(() {
          _filteredYards = yards;
          _isLoading = false;
        });
      }
    } catch (e) {
      // 使用Provider中的数据
      final provider = context.read<YardsProvider>();
      if (provider.yards.isEmpty) {
        await provider.loadYards();
      }
      setState(() {
        _filteredYards = provider.yards.where((y) => y.isFeatured).toList();
        _isLoading = false;
      });
    }
  }

  void _filterByLocation(String location) {
    setState(() {
      _selectedLocation = location;
      if (location == '全部') {
        _loadData();
      } else {
        _filteredYards = _filteredYards.where((y) => 
          y.location?.contains(location) == true
        ).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isLoggedIn) {
          return Scaffold(
            appBar: AppBar(title: const Text('自由换住')),
            body: _buildNotLoggedIn(),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('自由换住'),
            elevation: 0,
            actions: [
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/my-stays'),
                child: const Text('我的换住'),
              ),
            ],
          ),
          body: Column(
            children: [
              _buildBenefitCard(),
              _buildLocationFilter(),
              Expanded(child: _buildYardList()),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotLoggedIn() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.home_work_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('登录后使用换住功能', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const LoginScreen())),
            child: const Text('去登录'),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B1E3F), Color(0xFF6B1630)],
        ),
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.card_membership, color: Color(0xFFFFD700)),
              SizedBox(width: 8),
              Text(
                '会员换住权益',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '成为会员后，可免费入住全国合作小院',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildBenefitItem('每年12晚'),
              const SizedBox(width: 24),
              _buildBenefitItem('全国53家小院'),
              const SizedBox(width: 24),
              _buildBenefitItem('专属客服'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: Color(0xFFFFD700), size: 16),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 13)),
      ],
    );
  }

  Widget _buildLocationFilter() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _locations.length,
        itemBuilder: (context, index) {
          final loc = _locations[index];
          final isSelected = loc == _selectedLocation;
          return GestureDetector(
            onTap: () => _filterByLocation(loc),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF8B1E3F) : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  loc,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildYardList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredYards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('暂无可换住小院', style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: _filteredYards.length,
        itemBuilder: (context, index) {
          final yard = _filteredYards[index];
          return _YardCard(yard: yard);
        },
      ),
    );
  }
}

class _YardCard extends StatelessWidget {
  final Yard yard;

  const _YardCard({required this.yard});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        FadeUpPageRoute(page: YardDetailScreenV2(yardId: yard.id)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: CachedNetworkImage(
                    imageUrl: yard.coverImage ?? '',
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: Colors.grey[200]),
                    errorWidget: (_, __, ___) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B1E3F),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '可换住',
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    yard.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    yard.location ?? '',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber[600], size: 14),
                      const SizedBox(width: 4),
                      Text('${yard.rating}', style: const TextStyle(fontSize: 12)),
                      const Spacer(),
                      Text(
                        '会员免费',
                        style: TextStyle(
                          color: Colors.green[600],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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
