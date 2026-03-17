import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

/// 入住管理页面
/// 推荐官选择入住小院、管理入住状态
class CheckInManageScreen extends StatefulWidget {
  const CheckInManageScreen({super.key});

  @override
  State<CheckInManageScreen> createState() => _CheckInManageScreenState();
}

class _CheckInManageScreenState extends State<CheckInManageScreen> {
  bool _isCheckingIn = false;
  Map<String, dynamic>? _currentStay;
  List<Map<String, dynamic>> _stayHistory = [];
  bool _isLoading = true;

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
      // 获取入住记录
      final res = await ApiService.get('/user/stay-exchange');
      if (res['success']) {
        final list = res['list'] ?? res['data'] ?? [];
        
        // 查找当前入住中的记录
        final current = list.firstWhere(
          (e) => e['status'] == 'checked_in',
          orElse: () => null,
        );
        
        // 过滤历史记录
        final history = list.where((e) => 
          e['status'] == 'checked_out' || e['status'] == 'completed'
        ).toList();
        
        setState(() {
          _isCheckingIn = current != null;
          _currentStay = current != null ? _formatStay(current) : null;
          _stayHistory = history.map(_formatStay).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _formatStay(dynamic e) {
    return {
      'id': e['id'],
      'yardName': e['yard_name'] ?? e['yard']?['name'] ?? '小院',
      'location': e['yard']?['location'] ?? '',
      'checkIn': e['check_in'] ?? e['checkInDate'] ?? '',
      'checkOut': e['check_out'] ?? e['checkOutDate'] ?? '',
      'days': e['nights'] ?? e['days'] ?? 1,
      'status': e['status'] ?? 'pending',
      'rating': e['rating'],
      'yardId': e['yard_id'],
      'address': e['yard']?['address'] ?? '',
      'phone': e['yard']?['phone'] ?? '',
      'image': e['yard']?['cover_image'] ?? '',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isLoggedIn) {
          return Scaffold(
            appBar: AppBar(title: const Text('入住管理')),
            body: _buildNotLoggedIn(),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('入住管理'),
            elevation: 0,
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildCurrentStatus(),
                        _buildQuickActions(),
                        _buildStayHistory(),
                      ],
                    ),
                  ),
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
          const Text('登录后查看入住管理', style: TextStyle(color: Colors.grey)),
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

  Widget _buildCurrentStatus() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: _isCheckingIn
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1a5f3c), Color(0xFF2d8a5e)],
              )
            : null,
        color: _isCheckingIn ? null : Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: _isCheckingIn && _currentStay != null
          ? _buildCheckingInCard()
          : _buildNotCheckingInCard(),
    );
  }

  Widget _buildCheckingInCard() {
    return Column(
      children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 48),
        const SizedBox(height: 12),
        const Text(
          '当前入住中',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: _currentStay!['image'] ?? '',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.home),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentStay!['yardName'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentStay!['location'],
                          style: TextStyle(color: Colors.white.withOpacity(0.8)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '入住: ${_currentStay!['checkIn']}',
                          style: TextStyle(color: Colors.white.withOpacity(0.8)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _handleCheckOut(_currentStay!['id']),
                icon: const Icon(Icons.logout),
                label: const Text('办理退房'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1a5f3c),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotCheckingInCard() {
    return Column(
      children: [
        Icon(Icons.home_work_outlined, size: 48, color: Colors.grey[400]),
        const SizedBox(height: 12),
        Text(
          '当前没有入住中的小院',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('去预约入住'),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildActionCard(
              icon: Icons.calendar_today,
              title: '预约入住',
              onTap: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionCard(
              icon: Icons.history,
              title: '入住历史',
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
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
          children: [
            Icon(icon, color: const Color(0xFF1a5f3c), size: 32),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildStayHistory() {
    if (_stayHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '入住历史',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...(_stayHistory.map((stay) => _buildHistoryCard(stay))),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> stay) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: stay['image'] ?? '',
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                color: Colors.grey[200],
                child: const Icon(Icons.home, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stay['yardName'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${stay['checkIn']} ~ ${stay['checkOut']}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '${stay['days']}晚',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '已完成',
              style: TextStyle(color: Colors.green, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCheckOut(int stayId) async {
    try {
      await ApiService.post('/user/stay-exchange/$stayId/check-out');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('退房成功')),
      );
      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('退房失败: $e')),
      );
    }
  }
}
