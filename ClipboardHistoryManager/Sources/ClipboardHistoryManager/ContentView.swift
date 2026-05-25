import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var store = ClipboardStore.shared
    @State private var searchText = ""
    @State private var selectedFilter: ClipboardType? = nil
    @State private var hoveredItemId: UUID? = nil
    
    private let filters: [ClipboardType?] = [nil, .link, .code, .email, .phone, .file, .image, .text]
    
    var filteredItems: [ClipboardItem] {
        var items = store.items
        
        if let filter = selectedFilter {
            items = items.filter { $0.type == filter }
        }
        
        if !searchText.isEmpty {
            items = items.filter { $0.content.lowercased().contains(searchText.lowercased()) }
        }
        
        return items.sorted { a, b in
            if a.isPinned != b.isPinned {
                return a.isPinned && !b.isPinned
            }
            return a.timestamp > b.timestamp
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            searchBar
            
            filterScrollView
            
            Divider()
            
            itemsList
        }
        .frame(width: 400, height: 600)
        .background(VisualEffectView(material: .popover, blendingMode: .behindWindow))
    }
    
    private var headerView: some View {
        HStack {
            Text("📋 剪贴板历史")
                .font(.headline)
                .fontWeight(.bold)
            
            Spacer()
            
            Text("\(store.items.count) 条")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Menu {
                Button("清空历史") {
                    store.clearAll()
                }
                Button("设置") {
                    if let delegate = NSApp.delegate as? AppDelegate {
                        delegate.openSettings()
                    }
                }
                Divider()
                Button("退出") {
                    NSApp.terminate(nil)
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 16))
            }
            .menuStyle(BorderlessButtonMenuStyle())
            .frame(width: 30)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("搜索...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
    
    private var filterScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(filters, id: \.?.rawValue) { filter in
                    FilterButton(
                        title: filterTitle(filter),
                        icon: filterIcon(filter),
                        isSelected: filter == selectedFilter
                    ) {
                        selectedFilter = filter == selectedFilter ? nil : filter
                    }
                }
            }
            .padding(.horizontal, 12)
        }
        .padding(.bottom, 8)
    }
    
    private var itemsList: some View {
        ScrollView {
            LazyVStack(spacing: 4) {
                ForEach(filteredItems) { item in
                    ItemRow(
                        item: item,
                        isHovered: hoveredItemId == item.id,
                        onCopy: { store.copyToPasteboard(item) },
                        onPin: { store.pinItem(item) },
                        onDelete: { store.deleteItem(item) }
                    )
                    .onHover { hovering in
                        hoveredItemId = hovering ? item.id : nil
                    }
                }
                
                if filteredItems.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "clipboard")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("暂无剪贴板记录")
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 80)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
        }
    }
    
    private func filterTitle(_ filter: ClipboardType?) -> String {
        guard let filter = filter else { return "全部" }
        switch filter {
        case .link: return "链接"
        case .code: return "代码"
        case .email: return "邮箱"
        case .phone: return "手机"
        case .file: return "文件"
        case .image: return "图片"
        case .text: return "文本"
        }
    }
    
    private func filterIcon(_ filter: ClipboardType?) -> String {
        guard let filter = filter else { return "square.grid.2x2" }
        switch filter {
        case .link: return "link"
        case .code: return "chevron.left.forwardslash.chevron.right"
        case .email: return "envelope"
        case .phone: return "phone"
        case .file: return "doc"
        case .image: return "photo"
        case .text: return "text.alignleft"
        }
    }
}

struct FilterButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                Text(title)
                    .font(.caption)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? Color.accentColor : Color.gray.opacity(0.15))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ItemRow: View {
    let item: ClipboardItem
    let isHovered: Bool
    let onCopy: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: typeIcon)
                .foregroundColor(typeColor)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(displayContent)
                    .font(.system(size: 13))
                    .lineLimit(2)
                    .truncationMode(.tail)
                
                Text(timeString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isHovered {
                HStack(spacing: 4) {
                    Button(action: onPin) {
                        Image(systemName: item.isPinned ? "pin.fill" : "pin")
                            .foregroundColor(item.isPinned ? .yellow : .secondary)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            } else if item.isPinned {
                Image(systemName: "pin.fill")
                    .foregroundColor(.yellow)
                    .font(.system(size: 10))
            }
        }
        .padding(10)
        .background(item.isPinned ? Color.yellow.opacity(0.1) : Color.clear)
        .cornerRadius(8)
        .contentShape(Rectangle())
        .onTapGesture(perform: onCopy)
        .contextMenu {
            Button("复制", action: onCopy)
            Button(item.isPinned ? "取消置顶" : "置顶", action: onPin)
            Divider()
            Button("删除", action: onDelete)
        }
    }
    
    private var displayContent: String {
        if item.type == .image {
            return "📷 图片"
        }
        return item.content
    }
    
    private var typeIcon: String {
        switch item.type {
        case .link: return "link"
        case .code: return "chevron.left.forwardslash.chevron.right"
        case .email: return "envelope"
        case .phone: return "phone"
        case .file: return "doc"
        case .image: return "photo"
        case .text: return "text.alignleft"
        }
    }
    
    private var typeColor: Color {
        switch item.type {
        case .link: return .blue
        case .code: return .purple
        case .email: return .green
        case .phone: return .orange
        case .file: return .gray
        case .image: return .pink
        case .text: return .secondary
        }
    }
    
    private var timeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: item.timestamp, relativeTo: Date())
    }
}

struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}
