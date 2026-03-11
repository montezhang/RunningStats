# 在Codemagic上构建iOS应用指南

## 第一步：准备工作

### 1. 注册账号
- **Codemagic账号**: 访问 https://codemagic.io 注册（可用GitHub/Bitbucket登录）
- **Apple Developer账号**: 需要$99/年的开发者账号才能分发应用

### 2. 上传代码到GitHub
```bash
# 在项目目录初始化Git
git init
git add .
git commit -m "Initial commit: RunningStats iOS app"

# 创建GitHub仓库后
git remote add origin https://github.com/你的用户名/RunningStats.git
git push -u origin main
```

---

## 第二步：在Codemagic配置

### 1. 连接GitHub仓库
1. 登录 https://codemagic.io
2. 点击 "Add application"
3. 选择 "GitHub" 作为源
4. 授权并选择 `RunningStats` 仓库

### 2. 配置构建
选择 "iOS App" 模板，Codemagic会自动检测Xcode项目。

### 3. 设置Apple Developer证书
有两种方式：

#### 方式A：自动签名（推荐）
在Codemagic的 **Settings → Publishing → iOS code signing**:
1. 点击 "Add credentials"
2. 输入你的Apple ID和App-Specific Password
3. 选择 "Automatic signing"
4. 填写你的Team ID（从Apple Developer账号获取）

#### 方式B：手动签名
需要上传：
- Distribution Certificate (.p12)
- Provisioning Profile (.mobileprovision)

---

## 第三步：修改配置文件

### 更新 codemagic.yaml
编辑 `codemagic.yaml` 文件：

```yaml
workflows:
  ios-workflow:
    name: RunningStats iOS Workflow
    environment:
      xcode: latest
      cocoapods: default
    scripts:
      - name: Build iOS App
        script: |
          xcodebuild build \
            -project RunningStats.xcodeproj \
            -scheme RunningStats \
            -sdk iphoneos \
            -configuration Release \
            -archivePath build/RunningStats.xcarchive \
            archive
      - name: Export IPA
        script: |
          xcodebuild -exportArchive \
            -archivePath build/RunningStats.xcarchive \
            -exportOptionsPlist exportOptions.plist \
            -exportPath build/ipa
    artifacts:
      - build/ipa/*.ipa
      - build/RunningStats.xcarchive
    publishing:
      email:
        recipients:
          - your-email@example.com  # 改成你的邮箱
```

### 更新 exportOptions.plist
将 `YOUR_TEAM_ID` 替换为你的Apple Developer Team ID：
```xml
<key>teamID</key>
<string>你的TEAM_ID</string>
```

---

## 第四步：开始构建

### 在Codemagic网站操作：
1. 选择你的应用
2. 点击 "Start new build"
3. 选择分支和workflow
4. 点击 "Start build"

构建过程约5-15分钟。

---

## 第五步：下载和安装

### 构建成功后：
1. 在Codemagic的 **Build → Artifacts** 下载 `.ipa` 文件
2. 使用以下方式安装到设备：

#### 方式1：TestFlight（推荐）
1. 在App Store Connect上传IPA
2. 通过TestFlight分发给测试设备

#### 方式2：AltStore（免费，无需开发者账号）
1. 安装 AltStore (https://altstore.io)
2. 通过AltStore侧载IPA文件
3. 每7天需要重新签名

#### 方式3：Apple Configurator 2
需要Mac电脑和USB连接设备

---

## 常见问题

### Q: 没有Apple Developer账号怎么办？
A: 可以使用 **AltStore** 方式，免费签名（7天有效期）。

### Q: 构建失败怎么办？
A: 检查：
1. Team ID是否正确
2. 证书配置是否完整
3. 查看构建日志的具体错误

### Q: 如何获取Team ID？
A: 登录 https://developer.apple.com → Membership → Team ID

### Q: 如何获取App-Specific Password？
A: 登录 https://appleid.apple.com → 安全 → App专用密码 → 生成

---

## 项目结构

```
RunningStatsIOS/
├── RunningStats.xcodeproj/      # Xcode项目文件
│   ├── project.pbxproj
│   └── xcshareddata/
├── RunningStats/                # 源代码目录
│   ├── RunningStatsApp.swift    # 应用入口
│   ├── ContentView.swift        # 主界面
│   ├── HealthKitManager.swift   # 健康数据管理
│   └── Info.plist              # 权限配置
├── codemagic.yaml              # Codemagic配置
├── exportOptions.plist         # 打包配置
└── .gitignore                  # Git忽略文件
```

---

## 需要帮助？

- Codemagic文档: https://docs.codemagic.io
- Apple Developer: https://developer.apple.com
- 项目代码已保存在当前目录，可直接使用
