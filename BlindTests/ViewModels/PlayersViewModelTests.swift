//
//  PlayersViewModelTests.swift
//  Blind
//
//  Created by Alex on 3/16/26.
//

import Testing
@testable import Blind

@Suite("PlayersViewModel Tests")
@MainActor
struct PlayersViewModelTests {
    
    @Test("onCreatePlayer callback is called")
    func onCreatePlayerCallback() {
        let viewModel = PlayersViewModel()
        var callbackCalled = false
        
        viewModel.onCreatePlayer = {
            callbackCalled = true
        }
        
        viewModel.onCreatePlayer?()
        
        #expect(callbackCalled == true)
    }
    
    @Test("onPlayer callback is called with correct player")
    func onPlayerCallback() {
        let viewModel = PlayersViewModel()
        let player = Player(name: "Test", rating: 3.0)
        var receivedPlayer: Player?
        
        viewModel.onPlayer = { player in
            receivedPlayer = player
        }
        
        viewModel.onPlayer?(player)
        
        #expect(receivedPlayer?.name == "Test")
    }
}
