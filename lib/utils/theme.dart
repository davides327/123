import 'package:flutter/material.dart';

/// 伴隐风格统一版 - 主题配置
/// 设计理念：「归隐田园，诗意栖居」
/// 融合东方美学与现代简约，传递远离喧嚣、回归自然的宁静感

class AppTheme {
  // ===== 主色调 =====
  /// 伴隐红 - 品牌主色、重要按钮、强调元素
  static const Color primaryColor = Color(0xFF8B1E3F);
  
  /// 深绯红 - 标题、深色背景、底部导航
  static const Color primaryDark = Color(0xFF6B1630);
  
  /// 浅绯红 - 悬停态、次要强调
  static const Color primaryLight = Color(0xFFA62B52);
  
  // ===== 金色系 =====
  /// 古铜金 - 高亮、VIP标识、装饰元素
  static const Color accentColor = Color(0xFFC9A962);
  
  /// 浅金色 - 次要高亮、图标、分割线
  static const Color accentLight = Color(0xFFE8D5A3);
  
  /// 深金色 - VIP深色
  static const Color accentDark = Color(0xFFA88B4A);
  
  // ===== 背景色 =====
  /// 茶白色 - 页面背景、卡片底色
  static const Color backgroundColor = Color(0xFFF5F0E8);
  
  /// 宣纸白 - 纯白背景
  static const Color surfaceColor = Color(0xFFFDFCFA);
  
  /// 卡片背景
  static const Color cardColor = Colors.white;
  
  // ===== 文字色 =====
  /// 墨色 - 主要文字
  static const Color textPrimary = Color(0xFF2C2C2C);
  
  /// 深灰 - 次要文字
  static const Color textSecondary = Color(0xFF5A5A5A);
  
  /// 灰石 - 辅助信息
  static const Color textTertiary = Color(0xFF8A8A8A);
  
  /// 浅灰 - 占位符
  static const Color textHint = Color(0xFFB0B0B0);
  
  // ===== 边框和分割线 =====
  /// 边框色 - 米色调
  static const Color borderColor = Color(0xFFE8E3D9);
  
  /// 分割线 - 更浅的米色
  static const Color dividerColor = Color(0xFFF0EBE3);
  
  // ===== 功能色 =====
  /// 竹青色 - 成功状态、自然元素
  static const Color successColor = Color(0xFF7A9E7E);
  
  /// 警告黄
  static const Color warningColor = Color(0xFFE8C547);
  
  /// 错误红
  static const Color errorColor = Color(0xFFC75050);
  
  /// 信息蓝
  static const Color infoColor = Color(0xFF6B8E9E);
  
  // ===== 特殊效果色 =====
  /// 玻璃效果 - 白色
  static const Color glassWhite = Color(0x33FFFFFF);
  
  /// 玻璃效果 - 黑色
  static const Color glassBlack = Color(0x22000000);
  
  /// 遮罩层
  static const Color overlayColor = Color(0x80000000);
  
  // ===== 间距系统（基于8px网格）=====
  static const double spacing4 = 4;
  static const double spacing8 = 8;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
  static const double spacing40 = 40;
  static const double spacing48 = 48;
  
  // ===== 圆角系统 =====
  static const double radiusSmall = 4;      // 小标签、输入框
  static const double radiusMedium = 8;     // 小按钮、小卡片
  static const double radiusLarge = 12;     // 卡片、模块
  static const double radiusXL = 16;        // 大卡片、弹窗
  static const double radiusXXL = 24;       // 特殊装饰元素
  static const double radiusRound = 999;    // 完全圆角、头像、胶囊按钮

  // ===== 阴影系统 =====
  /// 小阴影 - 轻微浮起
  static List<BoxShadow> get shadowSmall => [
    BoxShadow(
      color: const Color(0x0A000000),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  /// 中等阴影 - 卡片浮起
  static List<BoxShadow> get shadowMedium => [
    BoxShadow(
      color: const Color(0x12000000),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
  
  /// 大阴影 - 弹窗浮起
  static List<BoxShadow> get shadowLarge => [
    BoxShadow(
      color: const Color(0x1A000000),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
  
  /// 金色光晕 - VIP元素
  static List<BoxShadow> get glowGold => [
    BoxShadow(
      color: const Color(0x40C9A962),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ];
  
  /// 红色光晕 - 重要按钮
  static List<BoxShadow> get glowPrimary => [
    BoxShadow(
      color: const Color(0x408B1E3F),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  
  // ===== 渐变系统 =====
  /// 主渐变 - Banner、特殊卡片
  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [Color(0xFF8B1E3F), Color(0xFF6B1630)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// 金色渐变 - VIP、会员
  static LinearGradient get accentGradient => const LinearGradient(
    colors: [Color(0xFFE8D5A3), Color(0xFFC9A962), Color(0xFFA88B4A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// 背景渐变 - 首页头部
  static LinearGradient get backgroundGradient => const LinearGradient(
    colors: [Color(0xFFF5F0E8), Color(0xFFFDFCFA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  /// 卡片渐变 - 详情页图片遮罩
  static LinearGradient get cardGradient => const LinearGradient(
    colors: [Colors.transparent, Color(0x80000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  /// 深色渐变 - 底部导航
  static LinearGradient get darkGradient => const LinearGradient(
    colors: [Color(0xFF6B1630), Color(0xFF4A0F20)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ===== 主题数据 =====
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        tertiary: accentLight,
        surface: surfaceColor,
        background: backgroundColor,
        error: errorColor,
        onPrimary: Colors.white,
        onSecondary: textPrimary,
        onSurface: textPrimary,
        onBackground: textPrimary,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: accentColor,
        unselectedItemColor: textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        unselectedLabelStyle: TextStyle(fontSize: 11),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0x20C9A962),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: accentColor);
          }
          return const IconThemeData(color: textTertiary);
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: primaryColor.withOpacity(0.3),
          padding: const EdgeInsets.symmetric(vertical: spacing12, horizontal: spacing24),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusRound), // 胶囊形
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: spacing12, horizontal: spacing24),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusRound), // 胶囊形
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: spacing16, vertical: spacing8),
          minimumSize: const Size(0, 40),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
        ),
        color: cardColor,
        margin: const EdgeInsets.all(0),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: backgroundColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: spacing16, vertical: spacing12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          borderSide: const BorderSide(color: errorColor, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          borderSide: const BorderSide(color: errorColor, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textTertiary, fontSize: 14),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: backgroundColor,
        selectedColor: const Color(0x20C9A962),
        disabledColor: backgroundColor.withOpacity(0.5),
        labelStyle: const TextStyle(fontSize: 12, color: textPrimary),
        secondaryLabelStyle: const TextStyle(fontSize: 12, color: textSecondary),
        padding: const EdgeInsets.symmetric(horizontal: spacing8, vertical: spacing4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusRound),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: dividerColor,
        circularTrackColor: dividerColor,
      ),
      dividerTheme: const DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 1,
      ),
      textTheme: const TextTheme(
        // 大标题 - 页面主标题（如详情页标题）
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
          height: 1.25,
        ),
        // 中标题 - 模块标题
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: -0.3,
          height: 1.3,
        ),
        // 小标题 - 卡片标题
        headlineSmall: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: -0.2,
          height: 1.35,
        ),
        // 大标题（卡片/列表）
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: -0.1,
          height: 1.4,
        ),
        // 中标题
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          letterSpacing: 0,
          height: 1.4,
        ),
        // 小标题
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          letterSpacing: 0,
          height: 1.4,
        ),
        // 大正文 - 主要内容
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: textPrimary,
          height: 1.5,
          letterSpacing: 0.1,
        ),
        // 中正文 - 次要内容
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textPrimary,
          height: 1.5,
          letterSpacing: 0.1,
        ),
        // 小正文 - 辅助内容
        bodySmall: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: textSecondary,
          height: 1.45,
          letterSpacing: 0.15,
        ),
        // 标签大
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: textPrimary,
          height: 1.35,
          letterSpacing: 0.2,
        ),
        // 标签中
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: textSecondary,
          height: 1.35,
          letterSpacing: 0.2,
        ),
        // 标签小 - 极小文字
        labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: textTertiary,
          height: 1.3,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
  
  // ===== 辅助方法 =====
  
  /// 价格文字样式 - 商业感强烈，醒目突出
  static TextStyle get priceStyle => const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: primaryColor,
    letterSpacing: -0.5,
    height: 1.2,
  );
  
  /// 价格大字样式 - 首页/详情页主价格
  static TextStyle get priceLargeStyle => const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: primaryColor,
    letterSpacing: -0.5,
    height: 1.15,
  );
  
  /// 价格小数样式
  static TextStyle get priceDecimalStyle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: primaryColor,
  );
  
  /// 原价样式 - 删除线
  static TextStyle get originalPriceStyle => const TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: textTertiary,
    decoration: TextDecoration.lineThrough,
    height: 1.3,
  );
  
  /// VIP金色文字
  static TextStyle get vipStyle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: accentColor,
    letterSpacing: 0.2,
  );
  
  /// 标签文字
  static TextStyle get tagStyle => const TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    letterSpacing: 0.3,
  );
  
  /// 数字强调 - 销量、评分等
  static TextStyle get numberStyle => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.3,
    height: 1.2,
  );
}
