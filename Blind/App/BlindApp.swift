//
//  BlindApp.swift
//  Blind
//
//  Created by Alex on 2/20/26.
//

import SwiftUI
import SwiftData

@main
struct BlindApp: App {
    var sharedModelContainer: ModelContainer = {
        modelContainer(isStoredInMemoryOnly: ProcessInfo.processInfo.arguments.contains("--uitesting"))
    }()
    
    @StateObject private var coordinator = AppCoordinator()
    var body: some Scene {
        WindowGroup {
            coordinator.start()
        }
        .modelContainer(sharedModelContainer)
    }
}
