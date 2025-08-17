//
//  StartAtLoginManager.swift
//  Clipboard Manager
//
//  Created by Sushil Kafle on 8/16/25.
//

import SwiftUI
import ServiceManagement

// Add this LaunchAtLoginManager class
class LaunchAtLoginManager {
    static let shared = LaunchAtLoginManager()
    
    var isEnabled: Bool {
        get {
            SMAppService.mainApp.status == .enabled
        }
        set {
            do {
                if newValue {
                    if SMAppService.mainApp.status == .enabled {
                        try? SMAppService.mainApp.unregister()
                    }
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to \(newValue ? "enable" : "disable") launch at login: \(error)")
            }
        }
    }
}
