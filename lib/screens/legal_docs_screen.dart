import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'web_view_screen.dart';

/// 法律文档页面
class LegalDocsScreen extends StatelessWidget {
  const LegalDocsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('法律文档'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        children: [
          _buildDocItem(
            context,
            icon: Icons.privacy_tip,
            title: '隐私政策',
            desc: '了解我们如何收集、使用和保护您的个人信息',
            path: '/docs/privacy.html',
          ),
          _buildDocItem(
            context,
            icon: Icons.description,
            title: '用户服务协议',
            desc: '用户与平台之间的权利义务关系',
            path: '/docs/agreement.html',
          ),
          _buildDocItem(
            context,
            icon: Icons.card_membership,
            title: '会员服务协议',
            desc: '会员权益说明、使用规则及退款政策',
            path: '/docs/membership.html',
          ),
          _buildDocItem(
            context,
            icon: Icons.money_off,
            title: '退款政策',
            desc: '订单退款、商品退货、会员退款的详细规则',
            path: '/docs/refund.html',
          ),
          _buildDocItem(
            context,
            icon: Icons.store,
            title: '商家入驻协议',
            desc: '商家入驻条件、权利义务、经营规范',
            path: '/docs/merchant.html',
          ),
          _buildDocItem(
            context,
            icon: Icons.warning,
            title: '免责声明',
            desc: '服务性质、信息准确性、责任限制等声明',
            path: '/docs/disclaimer.html',
          ),
        ],
      ),
    );
  }

  Widget _buildDocItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String desc,
    required String path,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WebViewScreen(
              title: title,
              url: 'http://43.156.176.64:3001$path',
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppTheme.dividerColor),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primaryColor, size: 24),
            ),
            const SizedBox(width: AppTheme.spacing16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}
