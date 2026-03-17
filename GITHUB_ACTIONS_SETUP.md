# GitHub Actions 自动打包配置指南

## 📁 文件位置

```
banyin_app/
└── .github/
    └── workflows/
        └── build.yml  ✅ 已创建
```

---

## 🔧 使用方式

### 1. 推送代码自动触发
```bash
git add .
git commit -m "feat: 新功能"
git push origin main
```

### 2. 手动触发
GitHub 仓库 → Actions → Flutter Build → Run workflow

---

## 🔐 需要配置的 Secrets

### Android 打包
**无需额外配置**，自动生成 APK

### iOS 打包（需要配置以下 Secrets）

#### 在 GitHub 仓库设置
Settings → Secrets and variables → Actions → New repository secret

| Secret 名称 | 说明 | 获取方式 |
|------------|------|----------|
| `IOS_CERTIFICATE_BASE64` | 开发证书 base64 | 见下方步骤 |
| `IOS_CERTIFICATE_PASSWORD` | 证书密码 | 导出时设置的密码 |
| `KEYCHAIN_PASSWORD` | 钥匙串密码 | 自定义一个 |
| `IOS_PROVISIONING_PROFILE_BASE64` | 描述文件 base64 | 见下方步骤 |
| `APP_STORE_CONNECT_API_KEY_ID` | API Key ID | App Store Connect |
| `APP_STORE_CONNECT_ISSUER_ID` | Issuer ID | App Store Connect |
| `APP_STORE_CONNECT_API_KEY_BASE64` | API Key 内容 | App Store Connect |

---

## 📱 iOS 证书获取步骤

### 1. 创建证书
1. 打开 **钥匙串访问** → 证书助理 → 从证书颁发机构请求证书
2. 保存 `.certSigningRequest` 文件
3. 访问 [Apple Developer](https://developer.apple.com/account)
4. Certificates → 创建证书 → Apple Distribution
5. 上传 `.certSigningRequest` 文件
6. 下载证书并双击安装

### 2. 导出证书为 base64
```bash
# 在 Mac 上执行
# 1. 打开钥匙串访问
# 2. 找到证书 → 右键导出 → 保存为 .p12
# 3. 设置密码（记住这个密码）

# 转换为 base64
base64 -i YourCertificate.p12 | pbcopy
# 粘贴到 IOS_CERTIFICATE_BASE64
```

### 3. 创建 Provisioning Profile
1. Apple Developer → Profiles → 创建
2. 选择 App Store → 选择 App ID
3. 选择证书 → 命名 → 下载
4. 转换为 base64：
```bash
base64 -i YourProfile.mobileprovision | pbcopy
# 粘贴到 IOS_PROVISIONING_PROFILE_BASE64
```

### 4. 创建 App Store Connect API Key
1. 访问 [App Store Connect](https://appstoreconnect.apple.com/access/integrations/api)
2. Users and Access → Integrations → In-House
3. 创建 API Key
4. 下载 `.p8` 文件（只能下载一次！）
5. 转换为 base64：
```bash
base64 -i AuthKey_XXXXX.p8 | pbcopy
# 粘贴到 APP_STORE_CONNECT_API_KEY_BASE64
```

---

## 🚀 开启 iOS 签名构建

配置好 Secrets 后，修改 `build.yml`：

```yaml
build-ios-signed:
  if: true  # 改为 true
```

---

## 📦 构建产物

构建完成后，在 Actions 页面可以下载：

| 产物 | 说明 |
|------|------|
| `android-apk` | Android APK 文件 |
| `android-aab` | Android App Bundle (上架用) |
| `ios-build` | iOS 无签名包 |
| `ios-ipa` | iOS IPA 文件 (配置签名后) |

---

## ⚠️ 注意事项

1. **iOS 构建需要付费 Apple Developer 账号**（¥688/年）
2. **首次配置建议在 Mac 本地测试**，确保签名正确
3. **API Key 的 .p8 文件只能下载一次**，务必保存好
4. **GitHub Actions 免费额度**：每月 2000 分钟（macOS runner 消耗更多）

---

## 📊 预计消耗

| Runner | 每次构建时间 | 消耗分钟 |
|--------|-------------|----------|
| ubuntu-latest (Android) | ~10分钟 | 10 |
| macos-latest (iOS) | ~20分钟 | 40 |

每月可构建约 **40 次** Android + iOS 组合

---

## 🎯 下一步

1. 创建 GitHub 仓库
2. 推送代码
3. 查看 Actions 自动构建
4. 下载 APK 测试

需要我帮你初始化 Git 仓库并推送吗？
