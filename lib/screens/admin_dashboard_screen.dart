import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 管理后台主页面 - 数据看板
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic> _dashboard = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/admin/dashboard');
      if (res['success']) {
        setState(() {
          _dashboard = res['data'] ?? res;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('管理后台'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDashboard),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 核心数据卡片
                    _buildStatsGrid(),
                    const SizedBox(height: 24),
                    
                    // 快捷操作
                    const Text('快捷操作', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildQuickActions(),
                    const SizedBox(height: 24),
                    
                    // 待办事项
                    const Text('待处理', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildPendingItems(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatsGrid() {
    final stats = [
      {'title': '今日订单', 'value': _dashboard['todayOrders'] ?? 0, 'icon': Icons.receipt_long, 'color': Colors.blue},
      {'title': '今日收入', 'value': '¥${_dashboard['todayRevenue'] ?? 0}', 'icon': Icons.attach_money, 'color': Colors.green},
      {'title': '用户总数', 'value': _dashboard['totalUsers'] ?? 0, 'icon': Icons.people, 'color': Colors.orange},
      {'title': '小院数量', 'value': _dashboard['totalYards'] ?? 0, 'icon': Icons.home_work, 'color': Colors.purple},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (stat['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(stat['icon'] as IconData, color: stat['color'] as Color, size: 20),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${stat['value']}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                stat['title'] as String,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {'icon': Icons.home_work, 'title': '小院管理', 'route': '/admin/yards'},
      {'icon': Icons.shopping_bag, 'title': '商品管理', 'route': '/admin/products'},
      {'icon': Icons.receipt_long, 'title': '订单管理', 'route': '/admin/bookings'},
      {'icon': Icons.people, 'title': '用户管理', 'route': '/admin/users'},
      {'icon': Icons.card_membership, 'title': '会员管理', 'route': '/admin/members'},
      {'icon': Icons.account_balance_wallet, 'title': '提现审核', 'route': '/admin/withdrawals'},
      {'icon': Icons.monetization_on, 'title': '购物金', 'route': '/admin/shopping-gold'},
      {'icon': Icons.settings, 'title': '系统设置', 'route': '/admin/settings'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return GestureDetector(
          onTap: () => Navigator.pushNamed(context, action['route'] as String),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(action['icon'] as IconData, color: AppTheme.primaryColor, size: 28),
                const SizedBox(height: 8),
                Text(
                  action['title'] as String,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPendingItems() {
    final pendingItems = [
      {'title': '待审核小院', 'count': _dashboard['pendingYards'] ?? 0, 'route': '/admin/yards?status=pending'},
      {'title': '待审核商品', 'count': _dashboard['pendingProducts'] ?? 0, 'route': '/admin/products?status=pending'},
      {'title': '待确认订单', 'count': _dashboard['pendingBookings'] ?? 0, 'route': '/admin/bookings?status=pending'},
      {'title': '待处理提现', 'count': _dashboard['pendingWithdrawals'] ?? 0, 'route': '/admin/withdrawals?status=pending'},
      {'title': '换住申请', 'count': _dashboard['pendingExchanges'] ?? 0, 'route': '/admin/exchanges'},
      {'title': '退款申请', 'count': _dashboard['pendingRefunds'] ?? 0, 'route': '/admin/refunds'},
    ];

    return Column(
      children: pendingItems.map((item) {
        final count = item['count'] as int;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: count > 0 ? Colors.red.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                count > 0 ? Icons.notifications_active : Icons.check_circle,
                color: count > 0 ? Colors.red : Colors.grey,
              ),
            ),
            title: Text(item['title'] as String),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () => Navigator.pushNamed(context, item['route'] as String),
          ),
        );
      }).toList(),
    );
  }
}
