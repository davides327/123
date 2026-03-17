import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 管理员订单管理后台
class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  List<dynamic> bookings = [];
  bool isLoading = true;
  String filterStatus = 'all'; // all, pending, confirmed, checked_in, checked_out

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => isLoading = true);
    try {
      String endpoint = '/admin/bookings';
      if (filterStatus != 'all') {
        endpoint += '?status=$filterStatus';
      }
      final res = await ApiService.get(endpoint);
      setState(() {
        bookings = res['list'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载失败: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('订单管理'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBookings,
          ),
        ],
      ),
      body: Column(
        children: [
          // 状态筛选
          _buildFilterTabs(),
          
          // 订单列表
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : bookings.isEmpty
                    ? _buildEmptyState()
                    : _buildBookingsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = [
      {'key': 'all', 'label': '全部'},
      {'key': 'pending', 'label': '待确认'},
      {'key': 'confirmed', 'label': '已确认'},
      {'key': 'checked_in', 'label': '入住中'},
      {'key': 'checked_out', 'label': '已退房'},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            final isActive = filterStatus == tab['key'];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(tab['label']!),
                selected: isActive,
                selectedColor: AppTheme.primaryColor,
                labelStyle: TextStyle(
                  color: isActive ? Colors.white : Colors.grey[700],
                  fontSize: 13,
                ),
                onSelected: (selected) {
                  if (selected) {
                    setState(() => filterStatus = tab['key']!);
                    _loadBookings();
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('暂无订单', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildBookingsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        return _buildBookingCard(bookings[index]);
      },
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final statusMap = {
      'pending': {'text': '待确认', 'color': Colors.orange},
      'confirmed': {'text': '已确认', 'color': Colors.blue},
      'checked_in': {'text': '入住中', 'color': Colors.green},
      'checked_out': {'text': '已退房', 'color': Colors.grey},
      'completed': {'text': '已完成', 'color': Colors.purple},
      'cancelled': {'text': '已取消', 'color': Colors.red},
    };
    
    final status = statusMap[booking['status_ext']] ?? 
                   statusMap[booking['status']] ?? 
                   {'text': booking['status'], 'color': Colors.grey};

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 顶部：订单号 + 状态
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '订单: ${booking['order_no'] ?? booking['id']}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (status['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status['text'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      color: status['color'] as Color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            
            // 小院信息
            Text(
              booking['yard_name'] ?? '小院',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            
            // 入住信息
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 6),
                Text(
                  '${booking['check_in']} ~ ${booking['check_out']}',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
                const SizedBox(width: 12),
                Text(
                  '(${booking['nights']}晚)',
                  style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            
            // 入住人
            Row(
              children: [
                Icon(Icons.person, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 6),
                Text(
                  '${booking['guest_name']} ${booking['guest_phone']}',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 4),
            
            // 金额
            Row(
              children: [
                Icon(Icons.payments, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 6),
                Text(
                  '¥${booking['final'] ?? booking['total'] ?? booking['amount'] ?? '0'}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentColor,
                  ),
                ),
              ],
            ),
            
            // 操作按钮
            if (booking['status_ext'] != 'completed' && 
                booking['status_ext'] != 'cancelled') ...[
              const SizedBox(height: 16),
              _buildActionButtons(booking),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> booking) {
    final status = booking['status_ext'] ?? booking['status'];
    
    List<Widget> buttons = [];
    
    if (status == 'pending') {
      buttons = [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _confirmBooking(booking['id']),
            icon: const Icon(Icons.check, size: 18),
            label: const Text('确认订单'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _cancelBooking(booking['id']),
            icon: const Icon(Icons.close, size: 18),
            label: const Text('取消'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
            ),
          ),
        ),
      ];
    } else if (status == 'confirmed') {
      buttons = [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _checkIn(booking['id']),
            icon: const Icon(Icons.login, size: 18),
            label: const Text('办理入住'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ];
    } else if (status == 'checked_in') {
      buttons = [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _checkOut(booking['id']),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('办理退房'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ];
    }

    return Row(children: buttons);
  }

  Future<void> _confirmBooking(int id) async {
    try {
      await ApiService.post('/admin/bookings/$id/confirm', body: {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('订单已确认')),
      );
      _loadBookings();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('操作失败: $e')),
      );
    }
  }

  Future<void> _cancelBooking(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认取消'),
        content: const Text('确定要取消这个订单吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('保留'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('取消订单'),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      try {
        // 调用取消API（假设存在）
        await ApiService.post('/admin/bookings/$id/cancel', body: {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('订单已取消')),
        );
        _loadBookings();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('操作失败: $e')),
        );
      }
    }
  }

  Future<void> _checkIn(int id) async {
    try {
      await ApiService.post('/admin/bookings/$id/check-in', body: {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('入住登记成功')),
      );
      _loadBookings();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('操作失败: $e')),
      );
    }
  }

  Future<void> _checkOut(int id) async {
    try {
      await ApiService.post('/admin/bookings/$id/check-out', body: {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('退房成功')),
      );
      _loadBookings();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('操作失败: $e')),
      );
    }
  }
}
