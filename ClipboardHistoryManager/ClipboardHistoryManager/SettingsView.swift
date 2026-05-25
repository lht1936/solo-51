import SwiftUI

struct SettingsView: View {
    @State private var selectedTab = 0
    @State private var sensitiveWords: [String] = []
    @State private var newWord = ""
    
    var body: some View {
        TabView(selection: $selectedTab) {
            GeneralSettingsView()
                .tabItem {
                    Label("通用", systemImage: "gear")
                }
                .tag(0)
            
            SensitiveWordsView()
                .tabItem {
                    Label("敏感词", systemImage: "eye.slash")
                }
                .tag(1)
            
            AboutView()
                .tabItem {
                    Label("关于", systemImage: "info.circle")
                }
                .tag(2)
        }
        .padding(20)
        .frame(width: 500, height: 350)
    }
}

struct GeneralSettingsView: View {
    @AppStorage("maxItems") private var maxItems = 200
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    
    var body: some View {
        Form {
            Toggle("开机自启动", isOn: $launchAtLogin)
                .onChange(of: launchAtLogin) { newValue in
                    setLaunchAtLogin(enabled: newValue)
                }
            
            Stepper(value: $maxItems, in: 50...500, step: 50) {
                Text("最大记录数: \(maxItems)")
            }
            
            Text("设置保留的剪贴板历史记录数量")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    private func setLaunchAtLogin(enabled: Bool) {
        let bundleIdentifier = Bundle.main.bundleIdentifier ?? ""
        let task = Process()
        task.launchPath = "/usr/bin/defaults"
        task.arguments = [
            "write",
            "\(NSHomeDirectory())/Library/Preferences/loginwindow.plist",
            "AutoLaunchedApplicationDictionary",
            "-array-add",
            "{ Path=\"\(Bundle.main.bundlePath)\"; Hide=0; }"
        ]
        if !enabled {
            task.arguments = [
                "delete",
                "\(NSHomeDirectory())/Library/Preferences/loginwindow.plist",
                "AutoLaunchedApplicationDictionary"
            ]
        }
        do {
            try task.run()
        } catch {
            print("设置开机自启动失败: \(error)")
        }
    }
}

struct SensitiveWordsView: View {
    @State private var sensitiveWords: [String] = []
    @State private var newWord = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("设置敏感词，包含敏感词的内容将不会被记录")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack {
                TextField("添加敏感词", text: $newWord)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("添加") {
                    addWord()
                }
                .disabled(newWord.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            
            List {
                ForEach(sensitiveWords, id: \.self) { word in
                    HStack {
                        Text(word)
                        Spacer()
                        Button(action: {
                            removeWord(word)
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundColor(.red)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .listStyle(BorderedListStyle())
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onAppear {
            loadWords()
        }
    }
    
    private func loadWords() {
        sensitiveWords = SensitiveWordFilter.shared.getSensitiveWords()
    }
    
    private func addWord() {
        let trimmed = newWord.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        SensitiveWordFilter.shared.addSensitiveWord(trimmed)
        newWord = ""
        loadWords()
    }
    
    private func removeWord(_ word: String) {
        SensitiveWordFilter.shared.removeSensitiveWord(word)
        loadWords()
    }
}

struct AboutView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "clipboard.fill")
                .font(.system(size: 64))
                .foregroundColor(.accentColor)
            
            Text("剪贴板历史管家")
                .font(.title)
                .fontWeight(.bold)
            
            Text("版本 1.0.0")
                .foregroundColor(.secondary)
            
            Text("一个简洁高效的剪贴板历史管理工具")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Spacer()
                .frame(height: 20)
            
            VStack(spacing: 8) {
                Text("功能特性:")
                    .fontWeight(.semibold)
                
                Text("• 记录最近200条剪贴板内容")
                Text("• 支持文本、图片、文件路径")
                Text("• 智能分类：链接、代码、邮箱、手机号")
                Text("• 搜索和置顶功能")
                Text("• 敏感词过滤")
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
