import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// 空状态组件 - 提供友好的无内容提示
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final String? actionText;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.actionText,
    this.onAction,
  });

  // 常用空状态
  static Widget searchEmpty({VoidCallback? onSearch}) => EmptyState(
    icon: Icons.search_off,
    title: '未找到相关内容',
    description: '换个关键词试试',
    actionText: '重新搜索',
    onAction: onSearch,
  );

  static Widget cartEmpty({VoidCallback? onGoShop}) => EmptyState(
    icon: Icons.shopping_cart_outlined,
    title: '购物车是空的',
    description: '快去挑选心仪的商品吧',
    actionText: '去逛逛',
    onAction: onGoShop,
  );

  static Widget orderEmpty({VoidCallback? onGoShop}) => EmptyState(
    icon: Icons.receipt_long_outlined,
    title: '暂无订单',
    description: '购买后订单会在这里显示',
    actionText: '去购物',
    onAction: onGoShop,
  );

  static Widget favoriteEmpty({VoidCallback? onGoShop}) => EmptyState(
    icon: Icons.favorite_outline,
    title: '还没有收藏',
    description: '收藏的商品会在这里显示',
    actionText: '去逛逛',
    onAction: onGoShop,
  );

  static Widget networkError({VoidCallback? onRetry}) => EmptyState(
    icon: Icons.wifi_off,
    title: '网络连接失败',
    description: '请检查网络后重试',
    actionText: '重新加载',
    onAction: onRetry,
  );

  static Widget loading() => const EmptyState(
    icon: Icons.hourglass_empty,
    title: '加载中...',
  );

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacing32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 图标 - 使用暖色调
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 48,
                color: AppTheme.primaryColor.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: AppTheme.spacing24),
            // 标题
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (description != null) ...[
              const SizedBox(height: AppTheme.spacing8),
              Text(
                description!,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: AppTheme.spacing24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
