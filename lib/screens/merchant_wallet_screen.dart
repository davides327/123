import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 商户账本页面
class MerchantWalletScreen extends StatefulWidget {
  const MerchantWalletScreen({super.key});

  @override
  State<MerchantWalletScreen> createState() => _MerchantWalletScreenState();
}

class _MerchantWalletScreenState extends State<MerchantWalletScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? account;
  List<dynamic> settlements = [];
  List<dynamic> withdrawals = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      final accountRes = await ApiService.get('/merchant/account');
      final settlementsRes = await ApiService.get('/merchant/settlements?limit=50');
      final withdrawalsRes = await ApiService.get('/merchant/withdrawals?limit=50');

      setState(() {
        account = accountRes['account'];
        settlements = settlementsRes['list'] ?? [];
        withdrawals = withdrawalsRes['list'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('商户账本'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: '账户'),
            Tab(text: '结算记录'),
            Tab(text: '提现记录'),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildAccountTab(),
                _buildSettlementsTab(),
                _buildWithdrawalsTab(),
              ],
            ),
    );
  }

  /// 账户概览
  Widget _buildAccountTab() {
    if (account == null) {
      return const Center(child: Text('暂无账户信息'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 账户余额卡片
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.primaryColor, AppTheme.primaryLight],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '可提现余额',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      '¥',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${(account!['available_balance'] ?? 0).toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBalanceItem('冻结中', account!['frozen_balance'] ?? 0),
                    _buildBalanceItem('累计收入', account!['total_income'] ?? 0),
                    _buildBalanceItem('已提现', account!['total_withdrawn'] ?? 0),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 提现按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showWithdrawDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '申请提现',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 说明
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '结算规则',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildRuleItem('结算周期', '订单完成后15天自动结算'),
                _buildRuleItem('提现门槛', '最低100元可提现'),
                _buildRuleItem('手续费', '无手续费'),
                _buildRuleItem('到账时间', '1-3个工作日'),
                _buildRuleItem('服务费', '平台收取${account!['fee_rate'] ?? 10}%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceItem(String label, num amount) {
    return Column(
      children: [
        Text(
          '¥${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildRuleItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  /// 结算记录
  Widget _buildSettlementsTab() {
    if (settlements.isEmpty) {
      return const Center(child: Text('暂无结算记录'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: settlements.length,
      itemBuilder: (context, index) {
        final item = settlements[index];
        return _buildSettlementCard(item);
      },
    );
  }

  Widget _buildSettlementCard(Map<String, dynamic> item) {
    final status = item['status'] ?? 'pending';
    final statusText = {
      'frozen': '冻结中',
      'settled': '已结算',
      'pending': '待结算',
    }[status] ?? status;

    final statusColor = {
      'frozen': Colors.orange,
      'settled': AppTheme.successColor,
      'pending': Colors.grey,
    }[status] ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '订单 ${item['order_no'] ?? item['order_id']}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('订单金额', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  Text(
                    '¥${item['order_amount']?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('平台服务费', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  Text(
                    '-¥${item['platform_fee']?.toStringAsFixed(2) ?? '0.00'}',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('商户所得', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  Text(
                    '¥${item['merchant_amount']?.toStringAsFixed(2) ?? '0.00'}',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (status == 'frozen') ...[
            const SizedBox(height: 8),
            Text(
              '预计结算：${item['settle_at'] ?? ''}',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ],
      ),
    );
  }

  /// 提现记录
  Widget _buildWithdrawalsTab() {
    if (withdrawals.isEmpty) {
      return const Center(child: Text('暂无提现记录'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: withdrawals.length,
      itemBuilder: (context, index) {
        final item = withdrawals[index];
        return _buildWithdrawalCard(item);
      },
    );
  }

  Widget _buildWithdrawalCard(Map<String, dynamic> item) {
    final status = item['status'] ?? 'pending';
    final statusText = {
      'pending': '待审核',
      'processing': '处理中',
      'completed': '已完成',
      'rejected': '已拒绝',
    }[status] ?? status;

    final statusColor = {
      'pending': Colors.orange,
      'processing': Colors.blue,
      'completed': AppTheme.successColor,
      'rejected': Colors.red,
    }[status] ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '¥${item['amount']?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    color: statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '到账银行卡：${item['bank_name']} (${item['bank_account']?.toString().substring(0, 4)}****${item['bank_account']?.toString().substring(item['bank_account'].toString().length - 4)})',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            '申请时间：${item['created_at']}',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          if (item['remark'] != null) ...[
            const SizedBox(height: 4),
            Text(
              '备注：${item['remark']}',
              style: TextStyle(fontSize: 12, color: Colors.red[400]),
            ),
          ],
        ],
      ),
    );
  }

  /// 提现对话框
  void _showWithdrawDialog() {
    if (account == null || (account?['available_balance'] ?? 0) < 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('可提现余额不足100元')),
      );
      return;
    }

    final amountController = TextEditingController();
    final bankNameController = TextEditingController();
    final bankAccountController = TextEditingController();
    final realNameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('申请提现'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '可提现：¥${(account?['available_balance'] ?? 0).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '提现金额',
                  hintText: '最低100元',
                  prefixText: '¥ ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: realNameController,
                decoration: const InputDecoration(
                  labelText: '真实姓名',
                  hintText: '与银行卡一致',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bankNameController,
                decoration: const InputDecoration(
                  labelText: '银行名称',
                  hintText: '如：中国工商银行',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bankAccountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '银行卡号',
                ),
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
              final amount = double.tryParse(amountController.text);
              if (amount == null || amount < 100) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('提现金额最低100元')),
                );
                return;
              }

              try {
                final res = await ApiService.post('/merchant/withdraw', body: {
                  'amount': amount,
                  'real_name': realNameController.text,
                  'bank_name': bankNameController.text,
                  'bank_account': bankAccountController.text,
                });

                if (res['success']) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(res['message'] ?? '申请成功')),
                  );
                  _loadData();
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('申请失败：$e')),
                );
              }
            },
            child: const Text('提交'),
          ),
        ],
      ),
    );
  }
}
