import 'package:flutter/material.dart';
import '../services/wechat_pay_service.dart';

/// 推荐官购买页面
/// ¥3000/半年 会员购买流程
class MemberPurchaseScreen extends StatefulWidget {
  const MemberPurchaseScreen({super.key});

  @override
  State<MemberPurchaseScreen> createState() => _MemberPurchaseScreenState();
}

class _MemberPurchaseScreenState extends State<MemberPurchaseScreen> {
  bool _isLoading = false;
  bool _agreeTerms = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('开通推荐官'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // 顶部卡片
                  _buildHeaderCard(),
                  
                  // 权益列表
                  _buildBenefitsSection(),
                  
                  // 购买须知
                  _buildNotesSection(),
                  
                  // 用户协议
                  _buildAgreementSection(),
                ],
              ),
            ),
          ),
          
          // 底部购买按钮
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1a5f3c),
            Color(0xFF2d8a5e),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1a5f3c).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // 标签
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '伴隐推荐官',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1a5f3c),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 价格
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¥',
                style: TextStyle(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const Text(
                '3000',
                style: TextStyle(
                  fontSize: 56,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white70),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '半年',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // 描述
          const Text(
            '开通推荐官，解锁预订权限，分销带货赚佣金',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '专属权益',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildBenefitItem(
            icon: Icons.hotel,
            iconColor: const Color(0xFF1a5f3c),
            title: '小院预订权限',
            desc: '解锁全部小院预订资格，享受会员折扣',
          ),
          
          _buildBenefitItem(
            icon: Icons.share,
            iconColor: const Color(0xFFFF6B00),
            title: '分销带货资格',
            desc: '分享商品赚佣金，每单最高20%返佣',
          ),
          
          _buildBenefitItem(
            icon: Icons.card_giftcard,
            iconColor: const Color(0xFFFFD700),
            title: '专属优惠券',
            desc: '每月赠送¥500优惠券包',
          ),
          
          _buildBenefitItem(
            icon: Icons.people,
            iconColor: const Color(0xFF1677FF),
            title: '专属客服',
            desc: '一对一专属客服，优先响应',
          ),
          
          _buildBenefitItem(
            icon: Icons.school,
            iconColor: const Color(0xFF9C27B0),
            title: '培训课程',
            desc: '免费参加线上线下推广培训',
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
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
            '购买须知',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          _buildNoteItem('会员有效期自开通之日起180天内有效'),
          _buildNoteItem('会员权益仅限本人使用，不可转让'),
          _buildNoteItem('开通后不支持退款，请谨慎购买'),
          _buildNoteItem('如有疑问请联系客服：400-xxx-xxxx'),
        ],
      ),
    );
  }

  Widget _buildNoteItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: Colors.grey,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgreementSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Checkbox(
            value: _agreeTerms,
            activeColor: const Color(0xFF1a5f3c),
            onChanged: (value) {
              setState(() => _agreeTerms = value ?? false);
            },
          ),
          Expanded(
            child: Wrap(
              children: [
                const Text(
                  '我已阅读并同意',
                  style: TextStyle(fontSize: 13),
                ),
                GestureDetector(
                  onTap: () {
                    // 打开用户协议
                  },
                  child: const Text(
                    '《推荐官服务协议》',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1a5f3c),
                      decoration: TextDecoration.underline,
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
            // 价格
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '¥3000.00',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF6B00),
                    ),
                  ),
                  Text(
                    '半年会员',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            
            // 购买按钮
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _canPurchase() ? _handlePurchase : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Text(
                        '立即开通',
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

  bool _canPurchase() {
    return _agreeTerms && !_isLoading;
  }

  Future<void> _handlePurchase() async {
    if (!_agreeTerms) {
      _showError('请先同意服务协议');
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      // 调用后端API创建订单并获取支付参数
      final result = await WechatPayService.purchaseMember(duration: 6);
      
      if (result['success'] == true) {
        // 模拟沙箱支付成功（实际应调用微信SDK）
        if (result['mode'] == 'sandbox') {
          // 模拟支付流程
          await Future.delayed(const Duration(seconds: 1));
          _showSuccessDialog();
        } else {
          // 真实微信支付 - 调用微信SDK
          final payParams = result['payParams'];
          // 这里调用 fluwx 或其他微信SDK
          // await Fluwx.pay(payParams);
          _showSuccessDialog();
        }
      } else {
        _showError(result['message'] ?? '支付失败');
      }
    } catch (e) {
      _showError('支付异常: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF1a5f3c).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified,
                size: 50,
                color: Color(0xFF1a5f3c),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '开通成功',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '恭喜您成为伴隐推荐官',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            Text(
              '有效期至 ${_calculateExpiryDate()}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(true);
            },
            child: const Text('开始使用'),
          ),
        ],
      ),
    );
  }

  String _calculateExpiryDate() {
    final expiry = DateTime.now().add(const Duration(days: 180));
    return '${expiry.year}-${expiry.month.toString().padLeft(2, '0')}-${expiry.day.toString().padLeft(2, '0')}';
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
