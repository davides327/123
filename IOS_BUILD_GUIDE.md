# 伴隐小院 iOS 打包方案

## ⚠️ 环境限制

当前服务器为 **Linux环境**，无法直接编译 iOS App。

**原因：**
- iOS 编译需要 **macOS + Xcode**
- Flutter iOS build 只能在 Mac 上执行

---

## 📱 推荐方案

### 方案1：Codemagic 云编译 (推荐 ⭐)

**步骤：**

1. **上传代码到 GitHub**
```bash
git init
git add .
git commit -m "v1.0.0 - iOS ready"
git remote add origin https://github.com/yourname/banyin-app.git
git push -u origin main
```

2. **注册 Codemagic**
   - 访问 https://codemagic.io
   - 使用 GitHub 账号登录
   - 添加伴隐小院项目

3. **配置签名证书**（首次需要）
   - Apple Developer 账号
   - 创建 iOS Distribution 证书
   - 上传证书到 Codemagic

4. **自动编译**
   - 每次推送代码自动触发编译
   - 完成后邮件通知下载 IPA

---

### 方案2：本地 Mac 编译

**环境要求：**
- MacBook / Mac mini / iMac
- macOS 12.0+
- Xcode 14.0+
- Flutter SDK

**命令：**
```bash
cd banyin_app

# 创建iOS项目
flutter create . --platforms=ios

# 获取依赖
flutter pub get

# 配置签名（首次打开Xcode设置）
open ios/Runner.xcworkspace

# 打包
flutter build ios --release
```

**输出：**
- 在 `build/ios/iphoneos/` 目录下找到 `Runner.app`
- 通过 Xcode 导出为 `.ipa` 文件

---

### 方案3：Mac 云服务器编译

**租用 Mac 云服务器：**
- AWS EC2 Mac Instance
- MacStadium
- Scaleway Mac Mini

**连接后执行：**
```bash
# SSH连接到Mac服务器
ssh user@mac-server-ip

cd /path/to/banyin_app
flutter pub get
flutter build ios --release
```

---

## 📝 配置文件

已创建以下配置文件：

| 文件 | 说明 |
|------|------|
| `codemagic.yaml` | Codemagic 云编译配置 |
| `IOS_BUILD.md` | iOS 打包详细文档 |

---

## 🚀 下一步

请告诉我：

1. **您是否使用 Codemagic 云编译？**
2. **是否需要在 Mac 上进行远程编译指导？**
3. **还是继续开发直播功能？**

选择后我将继续 🔰
