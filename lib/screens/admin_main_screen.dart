import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import 'admin_dashboard_screen.dart';
import 'admin_bookings_screen.dart';
import 'login_screen.dart';

/// 管理后台主入口
class AdminMainScreen extends StatefulWidget {
  final int initialIndex;
  
  const AdminMainScreen({super.key, this.initialIndex = 0});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  late int _currentIndex;

  final List<Widget> _screens = [
    const AdminDashboardScreen(),
    const AdminYardsScreen(),
    const AdminBookingsScreen(),
    const AdminUsersScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // 检查管理员权限
        if (!auth.isLoggedIn) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.admin_panel_settings, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('请先登录管理员账号'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: const Text('去登录'),
                  ),
                ],
              ),
            ),
          );
        }

        // 检查是否是管理员
        if (auth.user?.userType != 'admin') {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.block, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('无权访问管理后台'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('返回'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              // 左侧导航栏
              _buildSideNav(),
              
              // 主内容区域
              Expanded(
                child: _screens[_currentIndex],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSideNav() {
    return Container(
      width: 240,
      color: const Color(0xFF1a1a2e),
      child: Column(
        children: [
          // Logo区域
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.home_work, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Text(
                  '伴隐管理后台',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(color: Colors.white24, height: 1),
          
          // 导航菜单
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                _buildNavItem(Icons.dashboard, '数据看板', 0),
                _buildNavItem(Icons.home_work, '小院管理', 1),
                _buildNavItem(Icons.receipt_long, '订单管理', 2),
                _buildNavItem(Icons.people, '用户管理', 3),
                _buildNavItem(Icons.shopping_bag, '商品管理', 4),
                _buildNavItem(Icons.card_membership, '会员管理', 5),
                _buildNavItem(Icons.account_balance_wallet, '提现审核', 6),
                _buildNavItem(Icons.monetization_on, '购物金', 7),
              ],
            ),
          ),
          
          // 底部退出按钮
          const Divider(color: Colors.white24, height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white54),
            title: const Text('退出登录', style: TextStyle(color: Colors.white54)),
            onTap: () {
              context.read<AuthProvider>().logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String title, int index) {
    final isSelected = _currentIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.white54),
        title: Text(
          title,
          style: TextStyle(color: isSelected ? Colors.white : Colors.white70),
        ),
        onTap: () {
          if (index < 4) {
            setState(() => _currentIndex = index);
          } else {
            // 跳转到其他页面
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _getScreenByIndex(index)),
            );
          }
        },
      ),
    );
  }

  Widget _getScreenByIndex(int index) {
    switch (index) {
      case 4: return const AdminProductsScreen();
      case 5: return const AdminMembersScreen();
      case 6: return const AdminWithdrawalsScreen();
      case 7: return const AdminShoppingGoldScreen();
      default: return const AdminDashboardScreen();
    }
  }
}

// ==================== 以下是各管理页面的简化版本 ====================

/// 小院管理页面
class AdminYardsScreen extends StatefulWidget {
  const AdminYardsScreen({super.key});

  @override
  State<AdminYardsScreen> createState() => _AdminYardsScreenState();
}

class _AdminYardsScreenState extends State<AdminYardsScreen> {
  List<dynamic> _yards = [];
  bool _isLoading = true;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadYards();
  }

  Future<void> _loadYards() async {
    setState(() => _isLoading = true);
    try {
      String endpoint = '/admin/yards';
      if (_filterStatus != 'all') {
        endpoint += '?status=$_filterStatus';
      }
      final res = await ApiService.get(endpoint);
      setState(() {
        _yards = res['list'] ?? res['yards'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('小院管理'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadYards),
        ],
      ),
      body: Column(
        children: [
          _buildFilterTabs(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildYardList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _buildFilterChip('全部', 'all'),
          _buildFilterChip('待审核', 'pending'),
          _buildFilterChip('已上线', 'active'),
          _buildFilterChip('已下线', 'inactive'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return GestureDetector(
      onTap: () {
        setState(() => _filterStatus = value);
        _loadYards();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : Colors.grey[700]),
        ),
      ),
    );
  }

  Widget _buildYardList() {
    if (_yards.isEmpty) {
      return const Center(child: Text('暂无小院数据'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _yards.length,
      itemBuilder: (context, index) {
        final yard = _yards[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(yard['cover_image'] ?? ''),
            ),
            title: Text(yard['name'] ?? '未命名'),
            subtitle: Text('${yard['location'] ?? ''} · ¥${yard['price_per_night'] ?? 0}/晚'),
            trailing: _buildYardActions(yard),
          ),
        );
      },
    );
  }

  Widget _buildYardActions(Map<String, dynamic> yard) {
    final status = yard['status'] ?? yard['is_available'];
    
    if (status == 'pending' || status == 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: () => _approveYard(yard['id']),
            child: const Text('通过', style: TextStyle(color: Colors.green)),
          ),
          TextButton(
            onPressed: () => _rejectYard(yard['id']),
            child: const Text('拒绝', style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    }

    return IconButton(
      icon: Icon(
        yard['is_available'] == 1 ? Icons.toggle_on : Icons.toggle_off,
        color: yard['is_available'] == 1 ? Colors.green : Colors.grey,
      ),
      onPressed: () => _toggleYardStatus(yard['id']),
    );
  }

  Future<void> _approveYard(int yardId) async {
    try {
      await ApiService.post('/admin/yards/$yardId/approve', body: {'action': 'approve'});
      _loadYards();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('审核通过')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('操作失败: $e')));
    }
  }

  Future<void> _rejectYard(int yardId) async {
    try {
      await ApiService.post('/admin/yards/$yardId/approve', body: {'action': 'reject'});
      _loadYards();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已拒绝')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('操作失败: $e')));
    }
  }

  Future<void> _toggleYardStatus(int yardId) async {
    // TODO: 实现上下架功能
  }
}

/// 商品管理页面
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  List<dynamic> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/admin/products');
      setState(() {
        _products = res['list'] ?? res['products'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('商品管理'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final p = _products[index];
                return ListTile(
                  title: Text(p['name'] ?? ''),
                  subtitle: Text('¥${p['price']}'),
                );
              },
            ),
    );
  }
}

/// 用户管理页面
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/admin/users');
      setState(() {
        _users = res['list'] ?? res['users'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('用户管理'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final u = _users[index];
                return ListTile(
                  leading: CircleAvatar(child: Text(u['nickname']?[0] ?? u['phone']?[0] ?? '?')),
                  title: Text(u['nickname'] ?? u['phone'] ?? '未知用户'),
                  subtitle: Text(u['phone'] ?? ''),
                  trailing: Text(u['is_member'] == 1 ? '会员' : '普通用户'),
                );
              },
            ),
    );
  }
}

/// 会员管理页面
class AdminMembersScreen extends StatefulWidget {
  const AdminMembersScreen({super.key});

  @override
  State<AdminMembersScreen> createState() => _AdminMembersScreenState();
}

class _AdminMembersScreenState extends State<AdminMembersScreen> {
  List<dynamic> _members = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/admin/members');
      setState(() {
        _members = res['list'] ?? res['members'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('会员管理'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showActivateDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _members.length,
              itemBuilder: (context, index) {
                final m = _members[index];
                return ListTile(
                  title: Text(m['user']?['nickname'] ?? m['user']?['phone'] ?? '会员'),
                  subtitle: Text('等级: ${m['level']} · 到期: ${m['expire_date'] ?? ''}'),
                  trailing: m['is_active'] == 1 ? const Text('有效') : const Text('已过期'),
                );
              },
            ),
    );
  }

  void _showActivateDialog() {
    final phoneController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('激活会员'),
        content: TextField(
          controller: phoneController,
          decoration: const InputDecoration(labelText: '用户手机号'),
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(
            onPressed: () async {
              try {
                await ApiService.post('/admin/membership/activate', body: {'phone': phoneController.text});
                Navigator.pop(context);
                _loadMembers();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('激活成功')));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('激活失败: $e')));
              }
            },
            child: const Text('激活'),
          ),
        ],
      ),
    );
  }
}

/// 提现审核页面
class AdminWithdrawalsScreen extends StatefulWidget {
  const AdminWithdrawalsScreen({super.key});

  @override
  State<AdminWithdrawalsScreen> createState() => _AdminWithdrawalsScreenState();
}

class _AdminWithdrawalsScreenState extends State<AdminWithdrawalsScreen> {
  List<dynamic> _withdrawals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWithdrawals();
  }

  Future<void> _loadWithdrawals() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/admin/withdrawals');
      setState(() {
        _withdrawals = res['list'] ?? res['withdrawals'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('提现审核'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _withdrawals.length,
              itemBuilder: (context, index) {
                final w = _withdrawals[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('¥${w['amount'] ?? 0}'),
                    subtitle: Text('${w['user']?['nickname'] ?? ''} · ${w['created_at'] ?? ''}'),
                    trailing: w['status'] == 'pending'
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton(
                                onPressed: () => _processWithdrawal(w['id'], 'approve'),
                                child: const Text('通过', style: TextStyle(color: Colors.green)),
                              ),
                              TextButton(
                                onPressed: () => _processWithdrawal(w['id'], 'reject'),
                                child: const Text('拒绝', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          )
                        : Text(w['status'] ?? ''),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _processWithdrawal(int id, String action) async {
    try {
      await ApiService.post('/admin/withdrawals/$id/$action');
      _loadWithdrawals();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已$action')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('操作失败: $e')));
    }
  }
}

/// 购物金管理页面
class AdminShoppingGoldScreen extends StatefulWidget {
  const AdminShoppingGoldScreen({super.key});

  @override
  State<AdminShoppingGoldScreen> createState() => _AdminShoppingGoldScreenState();
}

class _AdminShoppingGoldScreenState extends State<AdminShoppingGoldScreen> {
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('购物金管理'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('发放购物金', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: '用户手机号',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: '金额',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: '备注',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _grantShoppingGold,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('发放购物金'),
              ),
            ),
            const SizedBox(height: 32),
            const Text('批量发放', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('批量发放功能开发中...')),
                );
              },
              child: const Text('批量发放给所有会员'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _grantShoppingGold() async {
    if (_phoneController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请填写完整信息')));
      return;
    }

    try {
      await ApiService.post('/admin/shopping-gold/grant', body: {
        'phone': _phoneController.text,
        'amount': double.parse(_amountController.text),
        'note': _noteController.text,
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('发放成功')));
      _phoneController.clear();
      _amountController.clear();
      _noteController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('发放失败: $e')));
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
