//
//  Clipboard_ManagerApp.swift
//  Clipboard Manager
//
//  Created by Sushil Kafle on 8/16/25.
//

import SwiftUI

@main
struct Clipboard_ManagerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowToolbarStyle(UnifiedWindowToolbarStyle(showsTitle: true))
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}
