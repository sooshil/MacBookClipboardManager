import Foundation
import AppKit

struct ClipboardItem: Identifiable, Codable, Hashable {
    let id: UUID
    let content: String
    let timestamp: Date
    let type: ClipboardType
    
    init(content: String, timestamp: Date, type: ClipboardType) {
        self.id = UUID()
        self.content = content
        self.timestamp = timestamp
        self.type = type
    }
    
    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: ClipboardItem, rhs: ClipboardItem) -> Bool {
        return lhs.id == rhs.id
    }
    
    enum ClipboardType: String, Codable, CaseIterable {
        case text = "text"
        case image = "image"
        case file = "file"
    }
}

class ClipboardManager: ObservableObject {
    @Published var items: [ClipboardItem] = []
    private var lastChangeCount: Int = 0
    private var timer: Timer?
    
    init() {
        loadItems()
        startMonitoring()
    }
    
    func startMonitoring() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            self.checkClipboard()
        }
    }
    
    func stopMonitoring() {
        timer?.invalidate()
    }
    
    private func checkClipboard() {
        let pasteboard = NSPasteboard.general
        
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        
        if let string = pasteboard.string(forType: NSPasteboard.PasteboardType.string), !string.isEmpty {
            let newItem = ClipboardItem(
                content: string,
                timestamp: Date(),
                type: .text
            )
            
            // Avoid duplicates
            if !items.contains(where: { $0.content == string }) {
                items.insert(newItem, at: 0)
                // Keep only last 100 items
                if items.count > 100 {
                    items.removeLast()
                }
                saveItems()
            }
        }
    }
    
    func copyToClipboard(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: NSPasteboard.PasteboardType.string)
    }
    
    func deleteItem(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveItems()
    }
    
    func clearAll() {
        items.removeAll()
        saveItems()
    }
    
    private func saveItems() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: "clipboardItems")
        }
    }
    
    private func loadItems() {
        if let data = UserDefaults.standard.data(forKey: "clipboardItems"),
           let decoded = try? JSONDecoder().decode([ClipboardItem].self, from: data) {
            items = decoded
        }
    }
}
