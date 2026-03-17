import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

/// 我的换住记录页面
class MyStaysScreen extends StatefulWidget {
  const MyStaysScreen({super.key});

  @override
  State<MyStaysScreen> createState() => _MyStaysScreenState();
}

class _MyStaysScreenState extends State<MyStaysScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _loadBookings();
    }
  }

  Future<void> _loadBookings() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      setState(() {
        _bookings = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);
    try {
      final status = _getStatusByTabIndex(_tabController.index);
      final response = await ApiService.get('/user/stay-exchange${status != null ? '?status=$status' : ''}');
      if (response['success']) {
        final list = response['list'] ?? response['data'] ?? [];
        setState(() {
          _bookings = list.map((e) => {
            'id': e['id'],
            'yardName': e['yard_name'] ?? e['yard']?['name'] ?? '小院',
            'location': e['yard']?['location'] ?? '',
            'image': e['yard']?['cover_image'] ?? '',
            'checkInDate': e['check_in'] ?? e['checkInDate'],
            'checkOutDate': e['check_out'] ?? e['checkOutDate'],
            'status': e['status'] ?? 'pending',
            'days': e['nights'] ?? e['days'] ?? 1,
            'ownerPhone': e['owner_phone'] ?? '',
            'address': e['yard']?['address'] ?? '',
          }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String? _getStatusByTabIndex(int index) {
    switch (index) {
      case 0: return null;
      case 1: return 'pending';
      case 2: return 'checked_in';
      case 3: return 'checked_out';
      default: return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isLoggedIn) {
          return Scaffold(
            appBar: AppBar(title: const Text('我的换住')),
            body: _buildNotLoggedIn(),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('我的换住'),
            elevation: 0,
            bottom: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF1a5f3c),
              unselectedLabelColor: Colors.grey,
              indicatorColor: const Color(0xFF1a5f3c),
              tabs: const [
                Tab(text: '全部'),
                Tab(text: '待入住'),
                Tab(text: '已入住'),
                Tab(text: '已完成'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildTabContent('全部'),
              _buildTabContent('待入住'),
              _buildTabContent('已入住'),
              _buildTabContent('已完成'),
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
          const Text('登录后查看换住记录', style: TextStyle(color: Colors.grey)),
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

  Widget _buildTabContent(String tab) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('暂无$tab记录', style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _bookings.length,
        itemBuilder: (context, index) => _BookingCard(
          booking: _bookings[index],
          onCheckIn: () => _handleCheckIn(_bookings[index]['id']),
          onCheckOut: () => _handleCheckOut(_bookings[index]['id']),
          onCancel: () => _handleCancel(_bookings[index]['id']),
        ),
      ),
    );
  }

  Future<void> _handleCheckIn(int id) async {
    try {
      await ApiService.post('/user/stay-exchange/$id/check-in');
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('入住成功')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('入住失败: $e')),
      );
    }
  }

  Future<void> _handleCheckOut(int id) async {
    try {
      await ApiService.post('/user/stay-exchange/$id/check-out');
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('退房成功')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('退房失败: $e')),
      );
    }
  }

  Future<void> _handleCancel(int id) async {
    try {
      await ApiService.post('/user/stay-exchange/$id/cancel');
      _loadBookings();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('取消成功')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('取消失败: $e')),
      );
    }
  }
}

class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback? onCheckIn;
  final VoidCallback? onCheckOut;
  final VoidCallback? onCancel;

  const _BookingCard({
    required this.booking,
    this.onCheckIn,
    this.onCheckOut,
    this.onCancel,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'checked_in': return Colors.green;
      case 'checked_out': return Colors.grey;
      case 'cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending': return '待入住';
      case 'checked_in': return '已入住';
      case 'checked_out': return '已完成';
      case 'cancelled': return '已取消';
      default: return '未知';
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = booking['status'] as String;
    final statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 图片
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: CachedNetworkImage(
              imageUrl: booking['image'] ?? '',
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: Colors.grey[200]),
              errorWidget: (_, __, ___) => Container(
                color: Colors.grey[200],
                child: const Icon(Icons.image, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        booking['yardName'] ?? '小院',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getStatusText(status),
                        style: TextStyle(color: statusColor, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(booking['location'] ?? '', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 8),
                Text('入住: ${booking['checkInDate']} - 退房: ${booking['checkOutDate']}'),
                const SizedBox(height: 8),
                Text('${booking['days']}晚'),
                if (status == 'pending') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onCancel,
                          child: const Text('取消'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onCheckIn,
                          child: const Text('办理入住'),
                        ),
                      ),
                    ],
                  ),
                ] else if (status == 'checked_in') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onCheckOut,
                      child: const Text('办理退房'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
