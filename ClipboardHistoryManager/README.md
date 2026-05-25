# 剪贴板历史管家

一个功能强大的 macOS 菜单栏剪贴板历史管理工具，使用 Swift 和 SwiftUI 开发。

## 🚀 快速开始

### 方式一：使用 Xcode 打开（推荐）

1. 双击 `ClipboardHistoryManager.xcodeproj` 文件
2. 在 Xcode 中选择你的开发团队（用于签名）
3. 点击运行按钮或按 `Cmd + R`

### 方式二：使用 Swift Package Manager

1. 在 Xcode 中选择 `File > Open`
2. 选择 `Package.swift` 文件
3. 等待依赖下载完成
4. 点击运行按钮

## ✨ 功能特性

- 📋 **常驻菜单栏** - 点击菜单栏 📋 图标即可访问
- 🔢 **记录最近 200 条** - 自动保存剪贴板历史记录
- 📝 **多种内容类型** - 支持文本、图片、文件路径
- 🔍 **搜索功能** - 快速查找历史记录
- 📌 **置顶功能** - 将重要内容固定在顶部
- 🤖 **智能分类** - 自动识别链接、代码、邮箱、手机号
- 🔒 **敏感词过滤** - 可设置敏感词不入库
- 🎨 **精美界面** - 使用 SwiftUI 构建的现代化界面

## 📖 使用说明

### 基本操作

1. **复制内容** - 正常使用 `Cmd + C` 复制任意内容
2. **查看历史** - 点击菜单栏 📋 图标查看所有历史记录
3. **重新复制** - 点击任意历史条目即可复制回剪贴板
4. **置顶内容** - 悬停在条目上，点击 📌 图标置顶
5. **删除内容** - 悬停在条目上，点击 🗑️ 图标删除

### 搜索和筛选

- 在顶部搜索框输入关键词进行搜索
- 点击分类标签筛选不同类型的内容：
  - 全部 | 链接 | 代码 | 邮箱 | 手机 | 文件 | 图片 | 文本

### 设置

点击菜单栏面板右上角的 `...` 按钮：

- **清空历史** - 清除所有非置顶的历史记录
- **设置** - 打开设置窗口
- **退出** - 退出应用

#### 设置选项

- **通用**：设置开机自启动、最大记录数（50-500）
- **敏感词**：添加/删除敏感词，包含敏感词的内容不会被记录
- **关于**：查看应用信息

## 📁 项目结构

```
ClipboardHistoryManager/
├── Sources/ClipboardHistoryManager/
│   ├── main.swift                 # 应用入口
│   ├── AppDelegate.swift          # 应用代理
│   ├── ClipboardItem.swift        # 数据模型
│   ├── ClipboardStore.swift       # 剪贴板存储和监听
│   ├── ContentClassifier.swift    # 智能分类引擎
│   ├── SensitiveWordFilter.swift  # 敏感词过滤
│   ├── ContentView.swift          # 主界面
│   └── SettingsView.swift         # 设置界面
├── ClipboardHistoryManager.xcodeproj/
├── Package.swift
└── README.md
```

## 🎯 核心模块说明

### [ClipboardStore.swift](file:///Users/linhongting/Documents/solo-51/ClipboardHistoryManager/Sources/ClipboardHistoryManager/ClipboardStore.swift)
- 每 0.5 秒检测剪贴板变化
- 自动识别文本、图片、文件类型
- 使用 UserDefaults 持久化存储
- 支持最多 200 条记录（可配置）

### [ContentClassifier.swift](file:///Users/linhongting/Documents/solo-51/ClipboardHistoryManager/Sources/ClipboardHistoryManager/ContentClassifier.swift)
- 使用正则表达式识别链接、邮箱、手机号
- 通过关键词和代码特征识别代码片段
- 支持多种编程语言扩展

### [SensitiveWordFilter.swift](file:///Users/linhongting/Documents/solo-51/ClipboardHistoryManager/Sources/ClipboardHistoryManager/SensitiveWordFilter.swift)
- 大小写不敏感的匹配
- 实时过滤敏感内容
- 数据持久化到 UserDefaults

## 🔧 系统要求

- macOS 14.0+ (Sonoma)
- Xcode 15.0+
- Swift 5.9+

## 🛠 技术栈

- **语言**: Swift 5.9
- **UI 框架**: SwiftUI
- **系统框架**: AppKit
- **数据持久化**: UserDefaults
- **其他**: Combine, Timer

## 💡 使用技巧

1. **置顶重要内容** - 常用的代码片段、邮箱地址等可以置顶，不会被自动清理
2. **设置敏感词** - 密码、密钥等敏感信息可以设置为敏感词，不会被记录
3. **快速搜索** - 使用搜索框快速找到历史记录
4. **分类筛选** - 使用分类标签快速找到特定类型的内容

## 📝 注意事项

- 应用运行在菜单栏，不会出现在 Dock 中
- 应用退出后，历史记录会保存在本地
- 置顶的内容不会被自动清理
- 图片数据存储在内存中，重启后会被清除

## 🔄 更新日志

### v1.0.0 (2024)
- 初始版本发布
- 支持文本、图片、文件路径记录
- 智能分类功能
- 搜索和筛选功能
- 置顶功能
- 敏感词过滤
