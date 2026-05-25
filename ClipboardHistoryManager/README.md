# 剪贴板历史管家

一个功能强大的 macOS 菜单栏剪贴板历史管理工具，使用 Swift 开发。

## 功能特性

- 📋 **常驻菜单栏** - 点击菜单栏图标即可访问
- 🔢 **记录最近 200 条** - 自动保存剪贴板历史记录
- 📝 **多种内容类型** - 支持文本、图片、文件路径
- 🔍 **搜索功能** - 快速查找历史记录
- 📌 **置顶功能** - 将重要内容固定在顶部
- 🤖 **智能分类** - 自动识别链接、代码、邮箱、手机号
- 🔒 **敏感词过滤** - 可设置敏感词不入库
- 🎨 **精美界面** - 使用 SwiftUI 构建的现代化界面

## 使用方法

### 打开项目

1. 使用 Xcode 打开 `ClipboardHistoryManager.xcodeproj`
2. 选择开发团队（用于签名）
3. 点击运行按钮或按 `Cmd + R`

### 使用应用

1. 应用启动后会在菜单栏显示 📋 图标
2. 点击图标打开剪贴板历史面板
3. 点击任意条目即可复制到剪贴板
4. 悬停在条目上可显示置顶和删除按钮
5. 使用顶部搜索框搜索历史记录
6. 使用分类标签筛选不同类型的内容

### 设置

点击菜单栏面板右上角的 `...` 按钮，选择「设置」：

- **通用设置**：设置开机自启动、最大记录数
- **敏感词**：添加/删除敏感词，包含敏感词的内容不会被记录

## 项目结构

```
ClipboardHistoryManager/
├── ClipboardHistoryManager/
│   ├── main.swift                 # 应用入口
│   ├── AppDelegate.swift          # 应用代理
│   ├── ClipboardItem.swift        # 数据模型
│   ├── ClipboardStore.swift       # 剪贴板存储和监听
│   ├── ContentClassifier.swift    # 智能分类引擎
│   ├── SensitiveWordFilter.swift  # 敏感词过滤
│   ├── ContentView.swift          # 主界面
│   └── SettingsView.swift         # 设置界面
├── ClipboardHistoryManager.xcodeproj/
└── Package.swift
```

## 系统要求

- macOS 14.0+
- Xcode 15.0+
- Swift 5.9+

## 技术栈

- Swift 5.9
- SwiftUI
- AppKit
- Combine
- UserDefaults (数据持久化)
