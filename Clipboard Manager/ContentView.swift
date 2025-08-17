//
//  ContentView.swift
//  Clipboard Manager
//
//  Created by Sushil Kafle on 8/16/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var clipboardManager = ClipboardManager()
    @State private var searchText = ""
    @State private var selectedItem: ClipboardItem?
    
    var filteredItems: [ClipboardItem] {
        if searchText.isEmpty {
            return clipboardManager.items
        } else {
            return clipboardManager.items.filter {
                $0.content.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        return formatter
    }
    
    var body: some View {
        NavigationView {
            // Left Sidebar - Item List
            VStack {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search clipboard history...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding()
                
                // Clipboard items list
                List(selection: $selectedItem) {
                    ForEach(filteredItems) { item in
                        ClipboardItemRow(item: item, dateFormatter: dateFormatter)
                            .tag(item)
                            .onTapGesture {
                                selectedItem = item
                            }
                    }
                    .onDelete(perform: deleteItems)
                }
                .listStyle(SidebarListStyle())
                .environment(\.defaultMinListRowHeight, 60)
                
                // Footer with item count and clear button
                HStack {
                    let text = clipboardManager.items.count == 1 ? "item" : "items"
                    Text("\(clipboardManager.items.count) \(text)")
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    // Add launch at login toggle
                    Toggle("Launch at Login", isOn: Binding(
                        get: { LaunchAtLoginManager.shared.isEnabled },
                        set: { LaunchAtLoginManager.shared.isEnabled = $0 }
                    ))
                    .toggleStyle(CheckboxToggleStyle())
                    
                    Button("Clear All") {
                        clipboardManager.clearAll()
                    }
                    .disabled(clipboardManager.items.isEmpty)
                }
                .padding()
            }
            .navigationTitle("Clipboard Manager")
            .frame(minWidth: 300)
            
            // Right Detail View
            if let selectedItem = selectedItem {
                ClipboardDetailView(item: selectedItem, clipboardManager: clipboardManager)
            } else {
                VStack {
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    Text("Select a clipboard item to view its content")
                        .foregroundColor(.secondary)
                        .font(.title2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minWidth: 700, minHeight: 400)
        .onAppear {
            // Select first item by default
            if let firstItem = filteredItems.first {
                selectedItem = firstItem
            }
        }
        .onChange(of: filteredItems) { oldItems, newItems in
            // Update selection if current item is no longer available
            if let currentSelection = selectedItem,
               !newItems.contains(where: { $0.id == currentSelection.id }) {
                selectedItem = newItems.first
            }
        }
    }
    
    private func deleteItems(offsets: IndexSet) {
        for index in offsets {
            let item = filteredItems[index]
            clipboardManager.deleteItem(item)
        }
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let dateFormatter: DateFormatter
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.content)
                .lineLimit(1)
                .font(.body)
                .truncationMode(.tail)
            
            Text(dateFormatter.string(from: item.timestamp))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button("Copy to Clipboard") {
                let pasteboard = NSPasteboard.general
                pasteboard.clearContents()
                pasteboard.setString(item.content, forType: NSPasteboard.PasteboardType.string)
            }
            Button("Delete", role: .destructive) {
                // Delete functionality would need to be passed through
            }
        }
    }
}

struct ClipboardDetailView: View {
    let item: ClipboardItem
    let clipboardManager: ClipboardManager
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .medium
        return formatter
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with timestamp and actions
            HStack {
                VStack(alignment: .leading) {
                    Text("Copied on")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(dateFormatter.string(from: item.timestamp))
                        .font(.headline)
                }
                
                Spacer()
                
                HStack {
                    Button("Copy to Clipboard") {
                        clipboardManager.copyToClipboard(item)
                    }
                    .buttonStyle(BorderedProminentButtonStyle())
                    
                    Button("Delete") {
                        clipboardManager.deleteItem(item)
                    }
                    .buttonStyle(BorderedButtonStyle())
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text("Content")
                    .font(.headline)
                
                ScrollView {
                    Text(item.content)
                        .font(.body)
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
                .background(Color(NSColor.textBackgroundColor))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(NSColor.separatorColor), lineWidth: 1)
                )
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

#Preview {
    ContentView()
}
