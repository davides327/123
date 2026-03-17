# 伴隐小院 - Flutter 移动应用

伴隐小院是一款专注于乡村民宿预订的移动应用，提供小院浏览、搜索、预订等功能。

## 功能特性

### 已完成功能

1. **首页** (`home_tab.dart`)
   - 顶部Banner和品牌展示
   - 快捷分类入口（山景、水景、田园等）
   - 精选小院推荐

2. **小院列表** (`yards_tab.dart`)
   - 小院列表展示
   - 下拉刷新
   - 价格、评分展示

3. **小院详情** (`yard_detail_screen.dart`)
   - 轮播图展示
   - 小院设施
   - 房型选择
   - 住客评价
   - 立即预订入口

4. **预订** (`booking_screen.dart`)
   - 日期选择
   - 人数选择
   - 联系人信息
   - 订单提交

5. **商品商城** (`shop_tab.dart`)
   - 商品列表展示
   - 商品分类

6. **我的** (`profile_tab.dart`)
   - 用户信息展示
   - 会员卡片
   - 菜单入口

7. **订单** (`my_bookings_screen.dart`, `orders_tab.dart`)
   - 订单列表
   - 订单筛选
   - 订单状态
   - 取消订单

8. **登录** (`login_screen.dart`)
   - 手机号登录

9. **搜索** (`search_screen.dart`)
   - 搜索建议
   - 搜索历史
   - 热门搜索

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/                   # 数据模型
│   ├── yard.dart            # 小院模型
│   ├── product.dart         # 商品模型
│   ├── booking.dart         # 订单模型
│   └── user.dart           # 用户模型
├── providers/               # 状态管理
│   ├── auth_provider.dart   # 认证状态
│   ├── yards_provider.dart  # 小院数据
│   └── cart_provider.dart   # 购物车
├── screens/                 # 页面
│   ├── splash_screen.dart   # 启动页
│   ├── login_screen.dart    # 登录页
│   ├── main_screen.dart     # 主页面
│   ├── home_tab.dart        # 首页
│   ├── yards_tab.dart       # 小院列表
│   ├── shop_tab.dart        # 商城
│   ├── orders_tab.dart      # 订单页
│   ├── profile_tab.dart     # 我的
│   ├── yard_detail_screen.dart
│   ├── booking_screen.dart
│   ├── my_bookings_screen.dart
│   └── search_screen.dart
├── services/
│   └── api_service.dart     # API服务
└── utils/
    └── theme.dart           # 主题配置
```

## 运行方式

### 1. 确保 Flutter 环境已安装

```bash
# 检查 Flutter 版本
flutter --version
```

### 2. 获取依赖

```bash
cd banyin_app
flutter pub get
```

### 3. 运行应用

```bash
flutter run
```

### 4. 构建 APK

```bash
flutter build apk --release
```

## API 配置

应用默认连接后端 API: `http://43.156.176.64:3000`

如需修改 API 地址，请编辑 `lib/services/api_service.dart` 中的 `baseUrl` 变量。

## 管理后台

管理后台位于项目根目录: `admin.html`

功能:
- 仪表盘统计
- 小院管理（审核、编辑）
- 商品管理
- 订单管理
- 用户管理

访问方式: 在浏览器中打开 `admin.html` 文件

---

## 版本信息

- 版本: 1.0.0
- 最后更新: 2024-03-10
