import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Web平台检测工具
class PlatformUtils {
  static bool get isWeb => kIsWeb;
  static bool get isMobile => !kIsWeb;
  static bool get isDesktop => kIsWeb;
  
  /// 是否是窄屏幕 (手机)
  static bool isNarrowScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }
  
  /// 是否是平板尺寸
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1200;
  }
  
  /// 是否是桌面尺寸
  static bool isDesktopScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }
}

/// 响应式布局断点
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 1200;
  static const double desktop = 1440;
}

/// 响应式Padding
class ResponsivePadding {
  static EdgeInsets get(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < Breakpoints.mobile) {
      return const EdgeInsets.all(12);
    } else if (width < Breakpoints.tablet) {
      return const EdgeInsets.all(24);
    } else {
      return const EdgeInsets.all(48);
    }
  }
  
  static EdgeInsets getHorizontal(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < Breakpoints.mobile) {
      return const EdgeInsets.symmetric(horizontal: 12);
    } else if (width < Breakpoints.tablet) {
      return const EdgeInsets.symmetric(horizontal: 32);
    } else {
      return const EdgeInsets.symmetric(horizontal: 64);
    }
  }
}

/// Web导航栏
class WebNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  
  const WebNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      color: Colors.white,
      child: Row(
        children: [
          const SizedBox(width: 24),
          // Logo
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF1B5E20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.home_work, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              const Text(
                '伴隐小院',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const Spacer(),
          // 导航项
          _buildNavItems(context),
          const SizedBox(width: 24),
        ],
      ),
    );
  }
  
  Widget _buildNavItems(BuildContext context) {
    final items = ['首页', '小院', '商城', '订单', '我的'];
    
    return Row(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final title = entry.value;
        final isSelected = currentIndex == index;
        
        return GestureDetector(
          onTap: () => onTap(index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected 
                  ? const Color(0xFF1B5E20).withOpacity(0.1) 
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              title,
              style: TextStyle(
                color: isSelected 
                    ? const Color(0xFF1B5E20) 
                    : const Color(0xFF666666),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Web底部导航（平板/桌面）
class WebBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  
  const WebBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    
    if (width >= 768) {
      return const SizedBox.shrink();
    }
    
    return Container(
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
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home, '首页'),
            _buildNavItem(1, Icons.message, '消息'),
            _buildNavItem(2, Icons.shopping_cart, '购物车'),
            _buildNavItem(3, Icons.person, '我的'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = currentIndex == index;
    
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? icon : _getOutlineIcon(icon),
              color: isSelected 
                  ? const Color(0xFFC41E3A) 
                  : const Color(0xFF999999),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected 
                    ? const Color(0xFFC41E3A) 
                    : const Color(0xFF999999),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  IconData _getOutlineIcon(IconData icon) {
    if (icon == Icons.home) return Icons.home_outlined;
    if (icon == Icons.home_work) return Icons.home_work_outlined;
    if (icon == Icons.store) return Icons.store_outlined;
    if (icon == Icons.receipt_long) return Icons.receipt_long_outlined;
    if (icon == Icons.person) return Icons.person_outline;
    return icon;
  }
}

/// 响应式网格
class ResponsiveGrid extends StatelessWidget {
  final int crossAxisCount;
  final List<Widget> children;
  final double spacing;
  final double mainSpacing;
  
  const ResponsiveGrid({
    super.key,
    this.crossAxisCount = 2,
    required this.children,
    this.spacing = 16,
    this.mainSpacing = 16,
  });
  
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    int cols = crossAxisCount;
    
    if (width >= 1200) {
      cols = crossAxisCount + 2;
    } else if (width >= 900) {
      cols = crossAxisCount + 1;
    } else if (width < 600) {
      cols = 1;
    }
    
    return Wrap(
      spacing: spacing,
      runSpacing: mainSpacing,
      children: children.map((child) {
        return SizedBox(
          width: (width - spacing * (cols + 1)) / cols,
          child: child,
        );
      }).toList(),
    );
  }
}
