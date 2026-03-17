import 'package:flutter/material.dart';

/// 会员充值页面
/// 支持：普通会员¥3000/年、银卡¥5000/年、金卡¥10000/年
class MemberRechargeScreen extends StatefulWidget {
  const MemberRechargeScreen({super.key});

  @override
  State<MemberRechargeScreen> createState() => _MemberRechargeScreenState();
}

class _MemberRechargeScreenState extends State<MemberRechargeScreen> {
  int _selectedPlan = 0;
  int _selectedPayment = 0;

  final List<Map<String, dynamic>> _plans = [
    {
      'name': '普通会员',
      'price': 3000.0,
      'originalPrice': 3600.0,
      'period': '年',
      'days': 365,
      'features': ['60天全国换住', '9折预订优惠', '直播分佣10%-20%', '专属客服'],
      'color': const Color(0xFF1a5f3c),
      'popular': false,
    },
    {
      'name': '银卡会员',
      'price': 5000.0,
      'originalPrice': 6000.0,
      'period': '年',
      'days': 365,
      'features': ['90天全国换住', '85折预订优惠', '直播分佣15%-25%', '专属客服', '每月¥500优惠券'],
      'color': const Color(0xFF8B7355),
      'popular': true,
    },
    {
      'name': '金卡会员',
      'price': 10000.0,
      'originalPrice': 12000.0,
      'period': '年',
      'days': 365,
      'features': ['120天全国换住', '8折预订优惠', '直播分佣20%-30%', '1对1专属顾问', '每月¥1000优惠券', '优先预订权'],
      'color': const Color(0xFFFFD700),
      'popular': false,
    },
  ];

  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': '微信支付', 'icon': Icons.chat_bubble, 'color': const Color(0xFF07C160)},
    {'name': '支付宝', 'icon': Icons.account_balance_wallet, 'color': const Color(0xFF1677FF)},
    {'name': '银行卡', 'icon': Icons.credit_card, 'color': const Color(0xFFFF6B00)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('会员充值'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // 当前会员状态
                  _buildCurrentStatus(),
                  
                  // 会员套餐选择
                  _buildPlanSection(),
                  
                  // 支付方式
                  _buildPaymentSection(),
                  
                  // 权益说明
                  _buildBenefitsCompare(),
                ],
              ),
            ),
          ),
          
          // 底部支付栏
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildCurrentStatus() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1a5f3c), Color(0xFF2d8a5e)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '普通会员',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a5f3c),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '有效期至 2026-03-10',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusItem('换住天数', '28天', '剩余'),
              _buildStatusItem('本月优惠券', '¥200', '已领取'),
              _buildStatusItem('累计佣金', '¥1,280', '已赚取'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String title, String value, String subtitle) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '选择会员套餐',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ..._plans.asMap().entries.map((entry) {
            final index = entry.key;
            final plan = entry.value;
            return _buildPlanCard(index, plan);
          }),
        ],
      ),
    );
  }

  Widget _buildPlanCard(int index, Map<String, dynamic> plan) {
    final isSelected = _selectedPlan == index;
    final color = plan['color'] as Color;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedPlan = index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        plan['name'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '¥${(plan['originalPrice'] as double).toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[400],
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '¥${(plan['price'] as double).toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '/${plan['period']}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (plan['popular'] == true)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B00),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '最受欢迎',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: (plan['features'] as List<String>).map((feature) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 14, color: color),
                        const SizedBox(width: 4),
                        Text(
                          feature,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
            
            // 选中标记
            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Icon(
                  Icons.check_circle,
                  color: color,
                  size: 24,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '支付方式',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: _paymentMethods.asMap().entries.map((entry) {
              final index = entry.key;
              final method = entry.value;
              final isSelected = _selectedPayment == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedPayment = index),
                  child: Container(
                    margin: EdgeInsets.only(right: index < 2 ? 12 : 0),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (method['color'] as Color).withOpacity(0.1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? method['color'] as Color
                            : Colors.grey[200]!,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          method['icon'] as IconData,
                          color: method['color'] as Color,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          method['name'] as String,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsCompare() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '权益对比',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildCompareRow('换住天数', ['60天', '90天', '120天']),
          _buildCompareRow('预订折扣', ['9折', '85折', '8折']),
          _buildCompareRow('直播分佣', ['10%-20%', '15%-25%', '20%-30%']),
          _buildCompareRow('优惠券', ['无', '¥500/月', '¥1000/月']),
          _buildCompareRow('专属服务', ['专属客服', '专属客服', '1对1顾问']),
        ],
      ),
    );
  }

  Widget _buildCompareRow(String title, List<String> values) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
          ...values.map((v) => Expanded(
            child: Text(
              v,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
          )),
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '¥${(_plans[_selectedPlan]['price'] as double).toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF6B00),
                    ),
                  ),
                  Text(
                    '立省¥${((_plans[_selectedPlan]['originalPrice'] as double) - (_plans[_selectedPlan]['price'] as double)).toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _handlePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                ),
                child: const Text(
                  '立即充值',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handlePayment() {
    // 跳转支付页面
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('正在支付 ¥${(_plans[_selectedPlan]['price'] as double).toStringAsFixed(0)}'),
        backgroundColor: const Color(0xFF1a5f3c),
      ),
    );
  }
}
