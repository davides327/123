# 网易七鱼客服系统接入指南

## 📞 接入步骤

### 第1步：注册网易七鱼

1. 访问 https://qiyukf.com/
2. 注册企业账号
3. 创建应用（获取AppKey）

### 第2步：获取配置信息

登录七鱼管理后台，获取以下信息：
- `AppKey` - 应用标识
- `AppSecret` - 应用密钥

### 第3步：集成Flutter SDK

```yaml
# pubspec.yaml
dependencies:
  netease_im_flutter: ^1.0.0  # 网易七鱼SDK
```

### 第4步：配置客服页面

创建 `lib/services/qiyu_service.dart`:

```dart
import 'package:netease_im_flutter/netease_im_flutter.dart';

class QiYuService {
  static final QiYuService _instance = QiYuService._internal();
  factory QiYuService() => _instance;
  
  String? appKey;
  
  void init(String appKey) {
    this.appKey = appKey;
    NIMService.init(appKey: appKey);
  }
  
  // 启动客服会话
  Future<void> startService() async {
    await NIMService.startCustomerService(
      appKey: appKey!,
      sceneId: 'default', // 场景ID
    );
  }
}
```

### 第5步：在APP中调用

修改 `customer_service_screen.dart`:

```dart
import '../services/qiyu_service.dart';

// 点击联系客服时
void _contactCustomerService() async {
  await QiYuService().startService();
}
```

---

## 🔧 快速接入方案（无需SDK）

如果暂时没有七鱼账号，可以使用简化方案：

### 方案A：生成咨询链接

在七鱼后台生成H5咨询链接：
```
https://qiyukf.com/h5/your_app_id
```

然后在WebView中加载：

```dart
// 直接加载七鱼H5页面
final controller = WebViewController()
  ..loadRequest(Uri.parse('你的七鱼咨询链接'));
```

### 方案B：生成小程序客服链接

在七鱼后台配置小程序客服消息功能，获取客服链接后配置到小程序。

---

## 📋 当前状态

| 项目 | 状态 |
|------|------|
| ✅ 客服页面UI | 已实现 |
| ⏳ 网易七鱼SDK | 需配置AppKey |
| ⏳ 真人客服对接 | 需七鱼后台配置 |

---

## 💰 费用

| 版本 | 价格 | 功能 |
|------|------|------|
| 免费版 | ¥0 | 基础客服机器人 |
| 专业版 | ¥999/月 | AI机器人+工单系统 |
| 企业版 | ¥2999/月 | 全功能+定制 |

---

## 📞 当前APP客服功能

当前APP已内置智能客服，可回答：
- 如何预订小院
- 退款政策
- 推荐官权益
- 换住规则
- 直播佣金
- 转人工客服

后续接入七鱼后，可升级为真人客服接待。

---

## ❓ 下一步

1. **注册网易七鱼** - https://qiyukf.com/
2. 获取AppKey后告诉我
3. 我帮你配置接入
