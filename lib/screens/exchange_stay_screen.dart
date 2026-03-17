import 'package:flutter/material.dart';

/// 自由换住中心
/// 会员选择小院进行换住
class ExchangeStayScreen extends StatefulWidget {
  const ExchangeStayScreen({super.key});

  @override
  State<ExchangeStayScreen> createState() => _ExchangeStayScreenState();
}

class _ExchangeStayScreenState extends State<ExchangeStayScreen> {
  // 换住天数余额
  int _remainingDays = 28;
  int _usedDays = 32;
  
  // 筛选条件
  String _selectedLocation = '全部';
  DateTime? _selectedDate;
  
  final List<String> _locations = ['全部', '浙江', '四川', '安徽', '山东', '云南'];
  
  final List<Map<String, dynamic>> _yards = [
    {
      'id': 1,
      'name': '清风小院',
      'location': '浙江·安吉',
      'price': 680,
      'exchangeDays': 2,
      'rating': 5.0,
      'image': 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=400',
      'tags': ['竹林环绕', '田园风光'],
      'facilities': ['WiFi', '停车场', '厨房'],
      'available': true,
    },
    {
      'id': 2,
      'name': '云水间',
      'location': '四川·都江堰',
      'price': 880,
      'exchangeDays': 3,
      'rating': 4.8,
      'image': 'https://images.unsplash.com/photo-1587061949409-02df41d5e562?w=400',
      'tags': ['山景房', '茶室'],
      'facilities': ['WiFi', '空调', '烧烤'],
      'available': true,
    },
    {
      'id': 3,
      'name': '稻香居',
      'location': '安徽·黟县',
      'price': 580,
      'exchangeDays': 1,
      'rating': 4.6,
      'image': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400',
      'tags': ['古村落', '徽派建筑'],
      'facilities': ['WiFi', '厨房'],
      'available': false,
    },
    {
      'id': 4,
      'name': '山海谣',
      'location': '山东·青岛',
      'price': 980,
      'exchangeDays': 4,
      'rating': 4.9,
      'image': 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=400',
      'tags': ['海景', '露台'],
      'facilities': ['WiFi', '空调', '停车场', '烧烤'],
      'available': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('自由换住'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              // 查看换住记录
            },
            child: const Text('换住记录'),
          ),
        ],
      ),
      body: Column(
        children: [
          // 换住余额卡片
          _buildBalanceCard(),
          
          // 筛选栏
          _buildFilterBar(),
          
          // 小院列表
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _yards.length,
              itemBuilder: (context, index) {
                return _buildYardCard(_yards[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1a5f3c), Color(0xFF2d8a5e)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                '换住余额',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white54),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '银卡会员',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBalanceItem('剩余天数', _remainingDays, '天', const Color(0xFFFFD700)),
              Container(width: 1, height: 60, color: Colors.white24),
              _buildBalanceItem('已使用', _usedDays, '天', Colors.white70),
              Container(width: 1, height: 60, color: Colors.white24),
              _buildBalanceItem('总计', _remainingDays + _usedDays, '天', Colors.white),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                // 充值更多天数
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('充值换住天数'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceItem(String label, int value, String unit, Color color) {
    return Column(
      children: [
        Text(
          '$value$unit',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // 地区筛选
            ..._locations.map((loc) {
              final isSelected = _selectedLocation == loc;
              return GestureDetector(
                onTap: () => setState(() => _selectedLocation = loc),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF1a5f3c)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    loc,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[700],
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }),
            
            // 日期选择
            GestureDetector(
              onTap: _selectDate,
              child: Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, 
                         size: 16, color: Colors.grey[700]),
                    const SizedBox(width: 6),
                    Text(
                      _selectedDate != null
                          ? '${_selectedDate!.month}/${_selectedDate!.day}'
                          : '选择日期',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 13,
                      ),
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

  Widget _buildYardCard(Map<String, dynamic> yard) {
    final isAvailable = yard['available'] as bool;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          // 图片区域
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.network(
                  yard['image'] as String,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              
              // 不可用遮罩
              if (!isAvailable)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(
                      child: Text(
                        '暂不可换住',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              
              // 标签
              Positioned(
                top: 12,
                left: 12,
                child: Row(
                  children: (yard['tags'] as List<String>).map((tag) {
                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              
              // 消耗天数
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B00),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '消耗${yard['exchangeDays']}天',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // 信息区域
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        yard['name'] as String,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Color(0xFFFFD700)),
                        const SizedBox(width: 4),
                        Text(
                          '${yard['rating']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, 
                         size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      yard['location'] as String,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '¥${yard['price']}/晚',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: (yard['facilities'] as List<String>).map((f) {
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[700],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isAvailable && _remainingDays >= (yard['exchangeDays'] as int)
                        ? () => _showExchangeDialog(yard)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1a5f3c),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _remainingDays >= (yard['exchangeDays'] as int)
                          ? '立即换住'
                          : '天数不足',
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

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _showExchangeDialog(Map<String, dynamic> yard) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    yard['image'] as String,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        yard['name'] as String,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        yard['location'] as String,
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('消耗换住天数'),
                  Text(
                    '${yard['exchangeDays']}天',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF6B00),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _confirmExchange(yard);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a5f3c),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('确认换住'),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmExchange(Map<String, dynamic> yard) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${yard['name']} 换住成功！'),
        backgroundColor: const Color(0xFF1a5f3c),
      ),
    );
  }
}
