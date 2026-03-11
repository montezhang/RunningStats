# 🚀 开始构建你的iOS应用

## 当前状态
✅ 项目代码已完成并提交到Git
✅ Codemagic配置文件已准备好
✅ 所有必需文件都已就绪

---

## 第一步：上传到GitHub（3分钟）

### 1. 在GitHub创建新仓库
1. 访问 https://github.com/new
2. 仓库名：`RunningStats`
3. 设为 **Private**（私有）
4. **不要**勾选 "Add a README file"
5. 点击 "Create repository"

### 2. 推送代码到GitHub
在终端执行（已为你准备好命令）：

```bash
cd /usr2/mengdiz/.openclaw/workspace/RunningStatsIOS

# 替换 YOUR_USERNAME 为你的GitHub用户名
git remote add origin https://github.com/YOUR_USERNAME/RunningStats.git
git branch -M main
git push -u origin main
```

---

## 第二步：在Codemagic构建（5分钟）

### 1. 注册Codemagic
- 访问 https://codemagic.io
- 点击 "Sign up with GitHub"（用GitHub账号登录）

### 2. 添加应用
1. 点击 "Add application"
2. 选择 "GitHub"
3. 授权Codemagic访问你的GitHub
4. 选择 `RunningStats` 仓库

### 3. 开始构建
1. 选择 "iOS App" 模板
2. 点击 "Start new build"
3. 等待5-10分钟

---

## 第三步：安装应用

### 方式A：有Apple Developer账号（$99/年）

#### 在Codemagic配置证书：
1. Settings → iOS code signing → Add credentials
2. 选择 "Automatic signing"
3. 输入Apple ID和App-Specific Password

#### 获取App-Specific Password：
1. 访问 https://appleid.apple.com
2. 登录 → 安全 → App专用密码
3. 点击"生成"，输入标签如"Codemagic"
4. 复制生成的密码

#### 构建并下载：
1. 重新构建项目
2. 构建成功后，在 Artifacts 下载 `.ipa` 文件
3. 通过 TestFlight 或 AltStore 安装

---

### 方式B：无Apple Developer账号（免费）

使用 **AltStore** 侧载：

#### 1. 安装AltStore
- 访问 https://altstore.io
- 下载Mac/Windows版本
- 连接iPhone到电脑
- 安装AltStore到手机

#### 2. 侧载应用
- 在Codemagic下载 `.ipa` 文件
- 打开AltStore
- 点击 "+" 添加IPA文件
- 应用将安装到手机（有效期7天）

---

## 常见问题

### Q: 构建失败了怎么办？
**A**: 查看构建日志，常见错误：
- 缺少证书：按上述步骤配置Apple Developer
- Team ID错误：在exportOptions.plist中修改teamID
- 依赖问题：检查Xcode版本

### Q: 如何获取Team ID？
**A**: 
1. 登录 https://developer.apple.com
2. 点击 "Membership"
3. 找到 "Team ID"

### Q: 没有GitHub账号？
**A**: 
1. 访问 https://github.com/signup
2. 免费注册即可

### Q: 7天重新签名太麻烦？
**A**: 建议购买Apple Developer账号（$99/年）：
- 应用有效期1年
- 可以上架App Store
- 可以使用TestFlight分发

---

## 项目文件说明

```
RunningStatsIOS/
├── RunningStats/              # 源代码
│   ├── RunningStatsApp.swift  # 应用入口
│   ├── ContentView.swift      # 主界面
│   ├── HealthKitManager.swift # 健康数据管理
│   └── Info.plist            # 权限配置
│
├── RunningStats.xcodeproj/   # Xcode项目
│
├── codemagic.yaml            # Codemagic构建配置
├── exportOptions.plist       # iOS打包配置
└── CODEMAGIC_GUIDE.md        # 详细文档
```

---

## 需要帮助？

查看详细文档：
- `CODEMAGIC_GUIDE.md` - Codemagic完整指南
- 访问 Codemagic文档：https://docs.codemagic.io

---

## 下一步建议

构建成功后，可以考虑：
1. 添加更多功能（图表、周统计等）
2. 集成Widget小组件
3. 开发Apple Watch版本
4. 添加跑步目标提醒

祝你构建成功！🎉
