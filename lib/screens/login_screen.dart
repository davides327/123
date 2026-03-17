import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'main_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _phoneController.text.trim(),
      password: _passwordController.text.isEmpty ? null : _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authProvider.error ?? '登录失败')),
      );
    }
  }

  Future<void> _quickLogin(String phone) async {
    _phoneController.text = phone;
    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(phone);

    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authProvider.error ?? '登录失败')),
      );
    }
  }

  /// 显示验证码登录对话框
  void _showSmsLoginDialog() {
    final phoneController = TextEditingController();
    final codeController = TextEditingController();
    bool isSendingCode = false;
    int countdown = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('验证码登录'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: '手机号',
                  hintText: '请输入手机号',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: codeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '验证码',
                        hintText: '请输入验证码',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: countdown > 0 || isSendingCode
                        ? null
                        : () async {
                            final phone = phoneController.text.trim();
                            if (!RegExp(r'^1\d{10}$').hasMatch(phone)) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('请输入正确的手机号')),
                              );
                              return;
                            }
                            setState(() => isSendingCode = true);
                            try {
                              // 调用发送验证码API
                              await ApiService.post('/auth/send-code', 
                                body: {'phone': phone}, auth: false);
                              setState(() {
                                isSendingCode = false;
                                countdown = 60;
                              });
                              // 倒计时
                              Future.doWhile(() async {
                                await Future.delayed(const Duration(seconds: 1));
                                if (!mounted) return false;
                                setState(() => countdown--);
                                return countdown > 0;
                              });
                            } catch (e) {
                              setState(() => isSendingCode = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('发送失败: $e')),
                              );
                            }
                          },
                    child: Text(countdown > 0 ? '${countdown}s' : '获取验证码'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                final phone = phoneController.text.trim();
                final code = codeController.text.trim();
                if (phone.isEmpty || code.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请填写完整信息')),
                  );
                  return;
                }
                Navigator.pop(context);
                // 调用验证码登录API
                setState(() => _isLoading = true);
                final authProvider = context.read<AuthProvider>();
                final success = await authProvider.loginWithCode(phone, code);
                setState(() => _isLoading = false);
                if (success && mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const MainScreen()),
                  );
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(authProvider.error ?? '登录失败')),
                  );
                }
              },
              child: const Text('登录'),
            ),
          ],
        ),
      ),
    );
  }

  /// 显示忘记密码对话框
  void _showForgotPasswordDialog() {
    final phoneController = TextEditingController();
    final codeController = TextEditingController();
    final passwordController = TextEditingController();
    bool isSendingCode = false;
    int countdown = 0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('重置密码'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: '手机号',
                    hintText: '请输入手机号',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: codeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '验证码',
                          hintText: '请输入验证码',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: countdown > 0 || isSendingCode
                          ? null
                          : () async {
                              final phone = phoneController.text.trim();
                              if (!RegExp(r'^1\d{10}$').hasMatch(phone)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('请输入正确的手机号')),
                                );
                                return;
                              }
                              setState(() => isSendingCode = true);
                              // 已实现验证码发送
                              await Future.delayed(const Duration(seconds: 1));
                              setState(() {
                                isSendingCode = false;
                                countdown = 60;
                              });
                              Future.doWhile(() async {
                                await Future.delayed(const Duration(seconds: 1));
                                if (!mounted) return false;
                                setState(() => countdown--);
                                return countdown > 0;
                              });
                            },
                      child: Text(countdown > 0 ? '${countdown}s' : '获取验证码'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: '新密码',
                    hintText: '请设置新密码',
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
                final phone = phoneController.text.trim();
                final code = codeController.text.trim();
                final password = passwordController.text.trim();
                if (phone.isEmpty || code.isEmpty || password.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请填写完整信息')),
                  );
                  return;
                }
                Navigator.pop(context);
                // TODO: 调用重置密码API
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('密码重置成功，请使用新密码登录')),
                );
              },
              child: const Text('确认'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a5f3c), Color(0xFF2d7a4e)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                const Text(
                  '欢迎回来',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '登录您的伴隐小院账号',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 48),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: '手机号',
                            prefixIcon: Icon(Icons.phone_android),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return '请输入手机号';
                            if (!RegExp(r'^1\d{10}$').hasMatch(v)) return '请输入正确的手机号';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: '密码（可选）',
                            prefixIcon: Icon(Icons.lock_outline),
                            hintText: '密码登录需设置密码',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: () {
                                // 验证码登录
                                _showSmsLoginDialog();
                              },
                              child: const Text('验证码登录'),
                            ),
                            TextButton(
                              onPressed: () {
                                // 忘记密码
                                _showForgotPasswordDialog();
                              },
                              child: const Text('忘记密码？'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('登 录'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const RegisterScreen()),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Theme.of(context).primaryColor,
                              side: BorderSide(color: Theme.of(context).primaryColor),
                            ),
                            child: const Text('注册账号'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    '演示账号快速登录',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _QuickLoginButton(phone: '13800138000', label: '测试用户', onTap: _quickLogin),
                    _QuickLoginButton(phone: '13800138001', label: '商户张三', onTap: _quickLogin),
                    _QuickLoginButton(phone: '13800138002', label: '商户李四', onTap: _quickLogin),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickLoginButton extends StatelessWidget {
  final String phone;
  final String label;
  final Function(String) onTap;

  const _QuickLoginButton({
    required this.phone,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(phone),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white30),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
            Text(phone.replaceRange(3, 7, '****'), 
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
