import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';
import '../services/api_service.dart';
import 'review_submit_screen.dart';
import 'refund_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isLoading = true;
  List<Booking> bookings = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadBookings();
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
    setState(() => isLoading = true);
    try {
      final status = _getStatusByTabIndex(_tabController.index);
      final response = await ApiService.get('/bookings${status != null ? '?status=$status' : ''}');
      if (response['success']) {
        // 兼容 list 和 data 两种返回格式
        final list = response['list'] ?? response['data'] ?? [];
        setState(() {
          bookings = (list as List)
              .map((e) => Booking.fromJson(e))
              .toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  String? _getStatusByTabIndex(int index) {
    switch (index) {
      case 0:
        return null; // 全部
      case 1:
        return 'pending';
      case 2:
        return 'confirmed';
      case 3:
        return 'completed';
      case 4:
        return 'cancelled';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的订单'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: const Color(0xFF1a5f3c),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF1a5f3c),
          tabs: const [
            Tab(text: '全部'),
            Tab(text: '待确认'),
            Tab(text: '已确认'),
            Tab(text: '已完成'),
            Tab(text: '已取消'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: List.generate(5, (index) => _buildBookingList()),
      ),
    );
  }

  Widget _buildBookingList() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookings.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          return _buildBookingCard(bookings[index]);
        },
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
          Text(
            '暂无订单',
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Booking booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '订单号: ${booking.orderNo}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                _buildStatusBadge(booking.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.yardName ?? '未知小院',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 8),
                    Text(
                      booking.checkIn != null
                          ? '${_formatDate(booking.checkIn!)} - ${_formatDate(booking.checkOut!)}'
                          : '日期待定',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '${booking.nights}晚',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.people_outline, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.guests}人入住',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '订单金额',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '¥${booking.total.toInt()}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFF6B00),
                      ),
                    ),
                  ],
                ),
                if (_showActionButtons(booking)) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // 退款按钮
                      if (_canRefund(booking))
                        TextButton(
                          onPressed: () => _applyRefund(booking),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.orange,
                            side: const BorderSide(color: Colors.orange),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          child: const Text('申请退款'),
                        ),
                      const SizedBox(width: 8),
                      // 评价按钮
                      if (_canReview(booking))
                        ElevatedButton(
                          onPressed: () => _submitReview(booking),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1a5f3c),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                          ),
                          child: const Text('去评价'),
                        ),
                      // 取消订单按钮
                      if (_canCancel(booking)) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => _cancelBooking(booking.id),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          child: const Text('取消订单'),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'pending':
        color = Colors.orange;
        text = '待确认';
        break;
      case 'confirmed':
        color = Colors.green;
        text = '已确认';
        break;
      case 'completed':
        color = const Color(0xFF1a5f3c);
        text = '已完成';
        break;
      case 'cancelled':
        color = Colors.red;
        text = '已取消';
        break;
      default:
        color = Colors.grey;
        text = '未知';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  bool _canCancel(Booking booking) {
    return booking.status == 'pending' || booking.status == 'confirmed';
  }

  bool _canRefund(Booking booking) {
    return booking.status == 'confirmed' || booking.status == 'paid';
  }

  bool _canReview(Booking booking) {
    return booking.status == 'completed';
  }

  bool _showActionButtons(Booking booking) {
    return _canCancel(booking) || _canRefund(booking) || _canReview(booking);
  }

  Future<void> _applyRefund(Booking booking) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RefundScreen(booking: booking),
      ),
    );
    
    if (result == true) {
      _loadBookings();
    }
  }

  Future<void> _submitReview(Booking booking) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewSubmitScreen(
          booking: booking,
          yardName: booking.yardName ?? '未知小院',
        ),
      ),
    );
    
    if (result == true) {
      _loadBookings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('评价成功！')),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('MM/dd').format(date);
  }

  Future<void> _cancelBooking(int bookingId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('取消订单'),
        content: const Text('确定要取消该订单吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('暂不取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定取消', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await ApiService.post('/bookings/$bookingId/cancel');
        if (response['success']) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('订单已取消')),
            );
          }
          _loadBookings();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('取消失败: $e')),
          );
        }
      }
    }
  }
}
