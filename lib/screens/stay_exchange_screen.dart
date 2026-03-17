import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 换住预约页面
class StayExchangeScreen extends StatefulWidget {
  const StayExchangeScreen({super.key});

  @override
  State<StayExchangeScreen> createState() => _StayExchangeScreenState();
}

class _StayExchangeScreenState extends State<StayExchangeScreen> {
  List<dynamic> yards = [];
  List<dynamic> myRequests = [];
  bool isLoading = true;
  bool isMember = false;
  double goldBalance = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        ApiService.get('/yards/exchangeable'),
        ApiService.get('/user/stay-exchange'),
        ApiService.get('/user/membership').catchError((_) => {'is_member': false}),
        ApiService.get('/user/shopping-gold').catchError((_) => {'account': {'balance': 0}}),
      ]);

      setState(() {
        yards = results[0]['list'] ?? [];
        myRequests = results[1]['list'] ?? [];
        isMember = results[2]['is_member'] ?? false;
        goldBalance = results[3]['account']?['balance'] ?? 0;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // 顶部横幅
          _buildHeader(),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 我的申请
                  if (myRequests.isNotEmpty) ...[
                    const Text(
                      '我的换住申请',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...myRequests.map((r) => _buildRequestCard(r)),
                    const SizedBox(height: 24),
                  ],
                  
                  // 可换住小院
                  const Text(
                    '可换住小院',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  if (yards.isEmpty)
                    _buildEmptyState()
                  else
                    ...yards.map((y) => _buildYardCard(y)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1a5f3c), Color(0xFF2E7D32)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.home_work,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '小院换住',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '用购物金兑换免费住宿',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildHeaderStat('购物金', '¥${goldBalance.toStringAsFixed(0)}'),
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _buildHeaderStat('会员状态', isMember ? '已开通' : '未开通'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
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

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.home_work_outlined,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            '暂无可换住小院',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final statusMap = {
      'pending': {'text': '审核中', 'color': Colors.orange},
      'approved': {'text': '已通过', 'color': Colors.green},
      'rejected': {'text': '已拒绝', 'color': Colors.red},
      'cancelled': {'text': '已取消', 'color': Colors.grey},
    };
    
    final status = statusMap[request['status']] ?? {'text': request['status'], 'color': Colors.grey};

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: (status['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              request['status'] == 'approved' ? Icons.check_circle : Icons.pending,
              color: status['color'] as Color,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request['yard_name'] ?? '小院',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${request['check_in']} ~ ${request['check_out']} (${request['nights']}晚)',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '¥${request['gold_cost']}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildYardCard(Map<String, dynamic> yard) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 图片
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              yard['cover_image'] ?? '',
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 150,
                color: Colors.grey[200],
                child: const Icon(Icons.home_work, color: Colors.grey),
              ),
            ),
          ),
          
          // 信息
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        yard['name'] ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '¥${yard['price_per_night']}/晚',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      yard['location'] ?? yard['district'] ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isMember
                        ? () => _showExchangeDialog(yard)
                        : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('请先开通会员')),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isMember
                          ? AppTheme.accentColor
                          : Colors.grey[300],
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      isMember ? '申请换住' : '需开通会员',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isMember ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showExchangeDialog(Map<String, dynamic> yard) {
    DateTime? checkIn;
    DateTime? checkOut;
    String contactName = '';
    String contactPhone = '';
    String remark = '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('申请换住 - ${yard['name']}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 入住日期
                ListTile(
                  title: Text(checkIn == null ? '选择入住日期' : '入住: ${checkIn.toString().split(' ')[0]}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now().add(const Duration(days: 7)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() => checkIn = date);
                    }
                  },
                ),
                
                // 退房日期
                ListTile(
                  title: Text(checkOut == null ? '选择退房日期' : '退房: ${checkOut.toString().split(' ')[0]}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: checkIn ?? DateTime.now().add(const Duration(days: 8)),
                      firstDate: (checkIn ?? DateTime.now()).add(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() => checkOut = date);
                    }
                  },
                ),
                
                // 计算费用
                if (checkIn != null && checkOut != null) ...[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.accentColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${checkOut!.difference(checkIn!).inDays}晚 × ¥${yard['price_per_night']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          Text(
                            '¥${(checkOut!.difference(checkIn!).inDays * (yard['price_per_night'] as num)).toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                
                // 联系人
                TextField(
                  decoration: const InputDecoration(
                    labelText: '联系人姓名',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => contactName = v,
                ),
                const SizedBox(height: 12),
                
                // 联系电话
                TextField(
                  decoration: const InputDecoration(
                    labelText: '联系电话',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  onChanged: (v) => contactPhone = v,
                ),
                const SizedBox(height: 12),
                
                // 备注
                TextField(
                  decoration: const InputDecoration(
                    labelText: '备注（可选）',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  onChanged: (v) => remark = v,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (checkIn == null || checkOut == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请选择日期')),
                  );
                  return;
                }
                if (contactName.isEmpty || contactPhone.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请填写联系方式')),
                  );
                  return;
                }
                
                try {
                  final res = await ApiService.post('/stay-exchange', body: {
                    'yard_id': yard['id'],
                    'check_in': checkIn.toString().split(' ')[0],
                    'check_out': checkOut.toString().split(' ')[0],
                    'contact_name': contactName,
                    'contact_phone': contactPhone,
                    'remark': remark,
                  });
                  
                  if (res['success']) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('申请已提交，请等待审核')),
                    );
                    _loadData();
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('提交失败: $e')),
                  );
                }
              },
              child: const Text('提交申请'),
            ),
          ],
        ),
      ),
    );
  }
}
