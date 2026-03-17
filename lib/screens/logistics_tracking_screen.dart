import 'package:flutter/material.dart';
import '../models/logistics.dart';

class LogisticsTrackingScreen extends StatefulWidget {
  final String orderNo;
  final int? productId;

  const LogisticsTrackingScreen({
    super.key,
    required this.orderNo,
    this.productId,
  });

  @override
  State<LogisticsTrackingScreen> createState() => _LogisticsTrackingScreenState();
}

class _LogisticsTrackingScreenState extends State<LogisticsTrackingScreen> {
  Logistics? logistics;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogistics();
  }

  Future<void> _loadLogistics() async {
    // 模拟数据
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      logistics = Logistics(
        id: 1,
        orderNo: widget.orderNo,
        courierName: '顺丰速运',
        courierPhone: '95353',
        trackingNumber: 'SF1234567890',
        status: 'transit',
        currentLocation: '上海分拨中心',
        estimatedTime: DateTime.now().add(const Duration(days: 2)),
        events: [
          LogisticsEvent(
            time: DateTime.now().subtract(const Duration(hours: 2)),
            status: '运输中',
            location: '上海分拨中心',
            description: '快件已到达上海分拨中心',
          ),
          LogisticsEvent(
            time: DateTime.now().subtract(const Duration(hours: 8)),
            status: '运输中',
            location: '杭州分拨中心',
            description: '快件已从杭州发出',
          ),
          LogisticsEvent(
            time: DateTime.now().subtract(const Duration(days: 1)),
            status: '已揽收',
            location: '杭州西湖营业部',
            description: '快件已揽收，准备发出',
          ),
          LogisticsEvent(
            time: DateTime.now().subtract(const Duration(days: 1)),
            status: '已下单',
            location: '系统',
            description: '商家已下单，等待揽收',
          ),
        ],
      );
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('物流追踪'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : logistics == null
              ? const Center(child: Text('暂无物流信息'))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          _buildCurrentStatus(),
          _buildTimeline(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1a5f3c), Color(0xFF2d8a5e)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.local_shipping, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  logistics!.courierName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '运单号: ${logistics!.trackingNumber}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {
                    // 复制运单号
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('运单号已复制')),
                    );
                  },
                  child: Row(
                    children: [
                      Text(
                        '复制',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.copy, size: 14, color: Colors.white.withOpacity(0.8)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(
                _getStatusIcon(logistics!.status),
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(height: 4),
              Text(
                _getStatusText(logistics!.status),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStatus() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '当前状态',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1a5f3c).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Color(0xFF1a5f3c),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      logistics!.currentLocation ?? '运输中',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (logistics!.estimatedTime != null)
                      Text(
                        '预计${_formatDate(logistics!.estimatedTime!)}送达',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '物流详情',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...logistics!.events.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            final isFirst = index == 0;
            
            return _buildTimelineItem(
              event: event,
              isFirst: isFirst,
              isLast: index == logistics!.events.length - 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required LogisticsEvent event,
    required bool isFirst,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: isFirst ? const Color(0xFF1a5f3c) : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.grey[200],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.status,
                    style: TextStyle(
                      fontWeight: isFirst ? FontWeight.bold : FontWeight.w500,
                      color: isFirst ? Colors.black : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.location} • ${_formatDateTime(event.time)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'picked_up':
        return Icons.check_circle;
      case 'transit':
        return Icons.local_shipping;
      case 'delivered':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return '待揽收';
      case 'picked_up':
        return '已揽收';
      case 'transit':
        return '运输中';
      case 'delivered':
        return '已送达';
      default:
        return '未知';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.month}月${date.day}日';
  }

  String _formatDateTime(DateTime date) {
    return '${date.month}月${date.day}日 ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
