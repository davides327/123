# iOS打包配置

## Bundle ID
- **Bundle Identifier**: com.banyin.xiaoyuan
- **应用名称**: 伴隐小院

## iOS配置

### 最低版本
- iOS 12.0

### 权限配置 (Info.plist)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要您的位置来查找附近的小院</string>
<key>NSCameraUsageDescription</key>
<string>需要相机来上传照片</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>需要相册来选择照片</string>
```

### 云编译方案

#### 方案1: Codemagic (推荐)
1. 登录 https://codemagic.io
2. 连接GitHub仓库
3. 使用以下 `codemagic.yaml`:

```yaml
workflows:
  ios-workflow:
    name: iOS Build
    max_build_duration: 60
    environment:
      flutter: stable
      xcode: latest
      cocoapods: default
    scripts:
      - name: Set up code signing
        script: |
          keychain initialize
          app-store-connect fetch-signing-files "com.banyin.xiaoyuan" --type IOS_APP_STORE
          keychain add-certificates
          xcode-project use-profiles
      - name: Flutter build
        script: |
          flutter packages pub get
          flutter build ios --release --no-codesign
    artifacts:
      - build/ios/iphoneos/Runner.app
```

#### 方案2: GitHub Actions
创建 `.github/workflows/ios.yml`:

```yaml
name: iOS Build
on:
  push:
    branches: [main]
jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter build ios --release --no-codesign
      - uses: actions/upload-artifact@v3
        with:
          name: ios-app
          path: build/ios/iphoneos/Runner.app
```

#### 方案3: 本地Mac编译
如果本地有Mac:
```bash
cd banyin_app
flutter create --platforms=ios
flutter build ios --release
```

## 本地iOS项目初始化

```bash
cd banyin_app

# 创建iOS项目
flutter create --org com.banyin --project-name banyin_app .

# 修改Bundle ID
# 编辑 ios/Runner.xcodeproj/project.pbxproj

# 配置签名
# 在Xcode中选择Team

# 打包
flutter build ios --release
```

## 输出文件
- iOS App: `build/ios/iphoneos/Runner.app`
- 可通过Xcode导出IPA
