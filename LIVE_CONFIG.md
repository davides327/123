# 直播功能配置说明

## 📺 直播功能已实现

### 已完成模块
- ✅ 直播列表页面
- ✅ 主播开播页面
- ✅ 观众观看页面
- ✅ 弹幕系统
- ✅ 点赞功能
- ✅ 直播商品挂载

### 待集成
- ⏳ 腾讯云直播SDK（推流）
- ⏳ 腾讯云播放器SDK（播放）

---

## 🔧 腾讯云直播接入步骤

### 第1步：注册腾讯云
访问 https://cloud.tencent.com 注册账号

### 第2步：开通云直播服务
1. 搜索"云直播"
2. 点击立即开通
3. 配置推流/播放域名

### 第3步：获取SDK

**Flutter插件：**
```yaml
dependencies:
  tencent_live_flutter: ^1.0.0
```

**或者原生集成：**
- iOS: TXLiteAVSDK_Smart.framework
- Android: LiteAVSDK_Smart.aar

### 第4步：配置推流地址
在 `lib/config/live_config.dart` 中配置：
```dart
class LiveConfig {
  static const String PUSH_DOMAIN = 'push.yourdomain.com';
  static const String PLAY_DOMAIN = 'play.yourdomain.com';
  static const String APP_NAME = 'banyin';
}
```

### 第5步：主播推流代码
```dart
import 'package:tencent_live_flutter/tencent_live_flutter.dart';

// 初始化
V2TXLivePusher pusher = V2TXLivePusher(V2TXLiveMode.TXLiveMode_RTMP);

// 开始推流
pusher.startPush(url);
pusher.startCamera(true);
```

### 第6步：观众播放代码
```dart
import 'package:tencent_live_flutter/tencent_live_flutter.dart';

// 初始化
V2TXLivePlayer player = V2TXLivePlayer();

// 开始播放
player.startPlay(url);
```

---

## 💰 费用预估

| 服务 | 费用 |
|------|------|
| 云直播基础版 | ¥25/月 |
| 流量费用 | ¥0.24/GB |
| 并发观看 | 免费10路 |

---

## 📱 测试方案

### 方案A：腾讯云体验（推荐）
- 免费体验7天
- 可测试完整功能

### 方案B：本地测试
- 使用本地RTMP服务器
- 如 nginx-rtmp-module

### 方案C：OBS测试
- 主播端用OBS推流
- 观众端用VLC播放器

---

## 🔗 相关链接

- 腾讯云直播文档：https://cloud.tencent.com/document/product/267
- Flutter直播SDK：https://pub.dev/packages/tencent_live_flutter
- 推流测试工具：https://obsproject.com

---

**当前状态：** 直播功能框架已完成，需接入腾讯云SDK后正式上线。
