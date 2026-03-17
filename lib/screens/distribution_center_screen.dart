import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

/// 分销中心页面
class DistributionCenterScreen extends StatefulWidget {
  const DistributionCenterScreen({super.key});

  @override
  State<DistributionCenterScreen> createState() => _DistributionCenterScreenState();
}

class _DistributionCenterScreenState extends State<DistributionCenterScreen> {
  bool isDistributor = false;
  Map<String, dynamic>? distributorInfo;
  List<dynamic> commissions = [];
  List<dynamic> withdrawals = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      // 获取分销商信息
      final infoRes = await ApiService.get('/distributor/info');
      
      if (infoRes['is_distributor']) {
        setState(() {
          isDistributor = true;
          distributorInfo = infoRes['distributor'];
        });
        
        // 并行获取佣金和提现记录
        final results = await Future.wait([
          ApiService.get('/distributor/commissions').catchError((_) => {'list': []}),
          ApiService.get('/distributor/withdrawals').catchError((_) => {'list': []}),
        ]);
        
        setState(() {
          commissions = results[0]['list'] ?? [];
          withdrawals = results[1]['list'] ?? [];
        });
      }
    } catch (e) {
      // 不是分销商，忽略错误
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _joinDistributor() async {
    try {
      final res = await ApiService.post('/distributor/join', body: {});
      if (res['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('成为分销商成功！邀请码：${res['invite_code']}')),
        );
        _loadData();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加入失败: $e')),
      );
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
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : isDistributor
                    ? _buildDistributorView()
                    : _buildJoinView(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF6B00), Color(0xFFFF9500)],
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
                          Icons.people,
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
                              '分销中心',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '分享赚钱，邀请好友享佣金',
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
                  if (isDistributor) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildHeaderStat('可提现', '¥${(distributorInfo?['available_commission'] ?? 0).toStringAsFixed(2)}'),
                        Container(
                          width: 1,
                          height: 30,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        _buildHeaderStat('累计佣金', '¥${(distributorInfo?['total_commission'] ?? 0).toStringAsFixed(2)}'),
                        Container(
                          width: 1,
                          height: 30,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        _buildHeaderStat('推广订单', '${distributorInfo?['total_orders'] ?? 0}'),
                      ],
                    ),
                  ],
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

  Widget _buildJoinView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.card_giftcard,
                  size: 64,
                  color: AppTheme.accentColor,
                ),
                const SizedBox(height: 20),
                const Text(
                  '成为分销商',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '分享专属邀请码，好友下单即可获得佣金分成',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                _buildBenefitItem(Icons.percent, '佣金比例', '10%-30%'),
                const SizedBox(height: 12),
                _buildBenefitItem(Icons.account_tree, '多级分销', '支持2级分销'),
                const SizedBox(height: 12),
                _buildBenefitItem(Icons.payments, '快速提现', '满100元可提现'),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _joinDistributor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      '立即加入',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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

  Widget _buildBenefitItem(IconData icon, String title, String desc) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.accentColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          desc,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildDistributorView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 邀请码卡片
          _buildInviteCodeCard(),
          const SizedBox(height: 16),
          
          // 提现按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showWithdrawDialog,
              icon: const Icon(Icons.account_balance_wallet),
              label: const Text('申请提现'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Tab切换
          DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: '佣金记录'),
                    Tab(text: '提现记录'),
                  ],
                ),
                SizedBox(
                  height: 400,
                  child: TabBarView(
                    children: [
                      _buildCommissionsList(),
                      _buildWithdrawalsList(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteCodeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          const Text(
            '我的邀请码',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.accentColor.withOpacity(0.3)),
            ),
            child: Text(
              distributorInfo?['invite_code'] ?? '---',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.accentColor,
                letterSpacing: 4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(
                text: '快来加入伴隐小院！邀请码：${distributorInfo?['invite_code']}',
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('邀请码已复制')),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('复制邀请码'),
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionsList() {
    if (commissions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('暂无佣金记录', style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: commissions.length,
      itemBuilder: (context, index) {
        final c = commissions[index];
        final isPositive = c['amount'] > 0;
        
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isPositive 
                ? Colors.green.withOpacity(0.1) 
                : Colors.red.withOpacity(0.1),
            child: Icon(
              isPositive ? Icons.add : Icons.remove,
              color: isPositive ? Colors.green : Colors.red,
              size: 20,
            ),
          ),
          title: Text(c['remark'] ?? '佣金'),
          subtitle: Text(c['created_at']?.toString().split(' ')[0] ?? ''),
          trailing: Text(
            '${isPositive ? '+' : ''}${c['amount'].toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isPositive ? Colors.green : Colors.red,
            ),
          ),
        );
      },
    );
  }

  Widget _buildWithdrawalsList() {
    if (withdrawals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.account_balance_wallet_outlined, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('暂无提现记录', style: TextStyle(color: Colors.grey[500])),
          ],
        ),
      );
    }
    
    final statusMap = {
      'pending': {'text': '待审核', 'color': Colors.orange},
      'processing': {'text': '处理中', 'color': Colors.blue},
      'completed': {'text': '已完成', 'color': Colors.green},
      'rejected': {'text': '已拒绝', 'color': Colors.red},
    };
    
    return ListView.builder(
      itemCount: withdrawals.length,
      itemBuilder: (context, index) {
        final w = withdrawals[index];
        final status = statusMap[w['status']] ?? {'text': w['status'], 'color': Colors.grey};
        
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue.withOpacity(0.1),
            child: const Icon(Icons.money_off, color: Colors.blue, size: 20),
          ),
          title: Text('提现 ¥${w['amount'].toStringAsFixed(2)}'),
          subtitle: Text(w['created_at']?.toString().split(' ')[0] ?? ''),
          trailing: Container(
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
              ),
            ),
          ),
        );
      },
    );
  }

  void _showWithdrawDialog() {
    final available = distributorInfo?['available_commission'] ?? 0;
    
    if (available < 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('可提现金额不足100元')),
      );
      return;
    }
    
    final amountController = TextEditingController(text: available.toStringAsFixed(0));
    String method = 'alipay';
    String account = '';
    String realName = '';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('申请提现'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('可提现金额：¥${available.toStringAsFixed(2)}', 
                   style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: '提现金额',
                  prefixText: '¥',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: method,
                decoration: const InputDecoration(
                  labelText: '提现方式',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'alipay', child: Text('支付宝')),
                  DropdownMenuItem(value: 'bank', child: Text('银行卡')),
                ],
                onChanged: (v) => method = v!,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: '账号',
                  hintText: '支付宝账号/银行卡号',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => account = v,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: '真实姓名',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => realName = v,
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
              final amount = double.tryParse(amountController.text) ?? 0;
              if (amount < 100) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('最低提现100元')),
                );
                return;
              }
              if (account.isEmpty || realName.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请填写完整信息')),
                );
                return;
              }
              
              try {
                await ApiService.post('/distributor/withdraw', body: {
                  'amount': amount,
                  'method': method,
                  'account': account,
                  'real_name': realName,
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('提现申请已提交')),
                );
                _loadData();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('申请失败: $e')),
                );
              }
            },
            child: const Text('提交申请'),
          ),
        ],
      ),
    );
  }
}
