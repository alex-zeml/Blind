//
//  ModelContainer.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

import SwiftData

func modelContainer(isStoredInMemoryOnly: Bool) -> ModelContainer {
    let schema = Schema([
        Tournament.self,
        PlayerScore.self,
        Player.self,
        Play.self,
        Court.self,
        Team.self
    ])
    let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: isStoredInMemoryOnly)

    do {
        return try ModelContainer(for: schema, configurations: [modelConfiguration])
    } catch {
        fatalError("Could not create ModelContainer: \(error)")
    }
}
