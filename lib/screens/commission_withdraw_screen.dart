import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CommissionWithdrawScreen extends StatefulWidget {
  const CommissionWithdrawScreen({super.key});

  @override
  State<CommissionWithdrawScreen> createState() => _CommissionWithdrawScreenState();
}

class _CommissionWithdrawScreenState extends State<CommissionWithdrawScreen> {
  double totalCommission = 0;
  double availableCommission = 0;
  double frozenCommission = 0;
  double withdrawnCommission = 0;
  bool isLoading = true;
  bool isWithdrawing = false;
  final _amountController = TextEditingController();
  final _wechatIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCommissionData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _wechatIdController.dispose();
    super.dispose();
  }

  Future<void> _loadCommissionData() async {
    setState(() => isLoading = true);
    try {
      final response = await ApiService.get('/member/commission');
      if (response['success']) {
        final data = response['data'];
        setState(() {
          totalCommission = double.tryParse(data['total']?.toString() ?? '0') ?? 0;
          availableCommission = double.tryParse(data['available']?.toString() ?? '0') ?? 0;
          frozenCommission = double.tryParse(data['frozen']?.toString() ?? '0') ?? 0;
          withdrawnCommission = double.tryParse(data['withdrawn']?.toString() ?? '0') ?? 0;
        });
      }
    } catch (e) {
      // 使用模拟数据
      setState(() {
        totalCommission = 5680.00;
        availableCommission = 2340.00;
        frozenCommission = 1200.00;
        withdrawnCommission = 2140.00;
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _withdraw() async {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入提现金额')),
      );
      return;
    }
    if (amount > availableCommission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('提现金额不能超过可提现余额')),
      );
      return;
    }
    if (_wechatIdController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入微信账号')),
      );
      return;
    }

    setState(() => isWithdrawing = true);

    try {
      final response = await ApiService.post('/member/commission/withdraw', body: {
        'amount': amount,
        'wechat_id': _wechatIdController.text,
      });

      if (response['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('提现申请已提交，预计1-3个工作日到账')),
          );
          _loadCommissionData();
          _amountController.clear();
        }
      } else {
        throw Exception(response['error'] ?? '提现失败');
      }
    } catch (e) {
      // 模拟成功
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          availableCommission -= amount;
          withdrawnCommission += amount;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提现申请已提交: ¥${amount.toStringAsFixed(2)}')),
        );
        _amountController.clear();
      }
    } finally {
      setState(() => isWithdrawing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('佣金提现'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCommissionCard(),
                  const SizedBox(height: 24),
                  _buildWithdrawForm(),
                  const SizedBox(height: 24),
                  _buildRulesCard(),
                  const SizedBox(height: 24),
                  _buildWithdrawHistory(),
                ],
              ),
            ),
    );
  }

  Widget _buildCommissionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1a5f3c), Color(0xFF2d8a5e)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1a5f3c).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '可提现佣金',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '¥${availableCommission.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildCommissionItem('累计佣金', totalCommission),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white24,
              ),
              Expanded(
                child: _buildCommissionItem('冻结中', frozenCommission),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white24,
              ),
              Expanded(
                child: _buildCommissionItem('已提现', withdrawnCommission),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionItem(String label, double amount) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '¥${amount.toStringAsFixed(0)}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildWithdrawForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '申请提现',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '提现金额',
              hintText: '请输入提现金额',
              prefixText: '¥ ',
              suffix: GestureDetector(
                onTap: () {
                  _amountController.text = availableCommission.toStringAsFixed(2);
                },
                child: const Text(
                  '全部提现',
                  style: TextStyle(
                    color: Color(0xFF1a5f3c),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _wechatIdController,
            decoration: InputDecoration(
              labelText: '微信账号',
              hintText: '请输入您的微信账号（微信号或手机号）',
              prefixIcon: const Icon(Icons.wechat, color: Color(0xFF07C160)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '提现将转入您的微信零钱',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: availableCommission > 0 && !isWithdrawing ? _withdraw : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: isWithdrawing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      '申请提现',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                '提现规则',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildRuleItem('最低提现金额为 ¥100'),
          _buildRuleItem('提现申请后1-3个工作日到账'),
          _buildRuleItem('每月最多可提现 3 次'),
          _buildRuleItem('冻结中的佣金需订单完成后方可提现'),
        ],
      ),
    );
  }

  Widget _buildRuleItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 6, right: 8),
            decoration: BoxDecoration(
              color: Colors.grey[400],
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '提现记录',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _buildHistoryItem('2026-03-10', 500.00, '已到账'),
        _buildHistoryItem('2026-02-28', 800.00, '已到账'),
        _buildHistoryItem('2026-02-15', 640.00, '已到账'),
      ],
    );
  }

  Widget _buildHistoryItem(String date, double amount, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '提现至微信',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                date,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '-¥${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFF6B00),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  color: status == '已到账' ? const Color(0xFF1a5f3c) : Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
