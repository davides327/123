# iOS 测试完整指南

## 快速开始（推荐）

### 第1步：准备一台 Mac（可借用）

你可以：
- 借用朋友的 Mac（1小时够用）
- 去网吧（如果有 Mac 电脑）
- 使用云 Mac 服务

### 第2步：安装 Flutter

```bash
# 1. 下载 Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable

# 2. 添加到环境变量
echo 'export PATH="$PATH:/path/to/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# 3. 检查安装
flutter doctor
```

### 第3步：构建 iOS

```bash
# 进入项目
cd banyin_app

# 获取依赖
flutter pub get

# 构建 iOS（无签名，用于测试）
flutter build ios --release --no-codesign
```

### 第4步：上传分发

#### 方式A：蒲公英（免费，最简单）

1. 访问 https://www.pgyer.com/
2. 注册账号 → 上传 IPA
3. 获取安装链接

#### 方式B：直接安装（需要 Mac）

```bash
# 用 Xcode 打开
open ios/Runner.xcworkspace

# 连接 iPhone，点击运行
```

---

## 常见问题

### Q: 没有 Mac 怎么办？
A: 
- 借用 1-2 小时
- 网吧可能没有 Mac
- 租用云 Mac（¥30/月）

### Q: 需要付费 Apple ID 吗？
A: 
- **免费** Apple ID：可安装 3 台设备
- **付费** Apple Developer：¥688/年，无限设备

### Q: IPA 文件怎么生成？
A: 
```bash
flutter build ios --release --no-codesign
# 输出目录：build/ios/iphoneos/Runner.app

# 转换为 IPA（Mac 上）
cd build/ios/iphoneos
zip -r ../Runner.ipa Runner.app
```

---

## 测试检查清单

- [ ] 页面加载速度
- [ ] 图片是否显示
- [ ] 登录功能
- [ ] 预订流程
- [ ] 收藏功能
- [ ] 商户端登录
- [ ] 聊天功能

---

## 技术支持

如果遇到问题，提供以下信息：
1. Mac 系统版本
2. Xcode 版本
3. Flutter 版本（`flutter --version`）
4. 错误截图
