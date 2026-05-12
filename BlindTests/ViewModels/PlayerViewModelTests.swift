//
//  PlayerViewModelTests.swift
//  Blind
//
//  Created by Alex on 3/13/26.
//

import Testing
internal import SwiftData
@testable import Blind

@Suite("PlayerViewModel Tests")
@MainActor 
struct PlayerViewModelTests {
    
    // MARK: - Initialization Tests
    
    @Test("Initialize with nil player creates empty viewModel")
    func initWithNilPlayer() {
        let viewModel = PlayerViewModel(player: nil)
        
        #expect(viewModel.player == nil)
        #expect(viewModel.name == "")
        #expect(viewModel.rating == nil)
        #expect(viewModel.nameError == nil)
        #expect(viewModel.ratingError == nil)
    }
    
    @Test("Initialize with existing player populates viewModel")
    func initWithExistingPlayer() {
        let player = Player(name: "Test Player", rating: 3.5)
        let viewModel = PlayerViewModel(player: player)
        
        #expect(viewModel.player != nil)
        #expect(viewModel.name == "Test Player")
        #expect(viewModel.rating == 3.5)
    }
    
    // MARK: - Name Validation Tests
    
    @Test("Validate name - unique name has no error")
    func validateUniqueName() {
        let existingPlayer = Player(name: "Existing", rating: 3.0)
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = "NewPlayer"
        
        viewModel.validateName(existingPlayers: [existingPlayer])
        
        #expect(viewModel.nameError == nil)
    }
    
    @Test("Validate name - duplicate name shows error")
    func validateDuplicateName() {
        let existingPlayer = Player(name: "Existing", rating: 3.0)
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = "existing"  // Case insensitive
        
        viewModel.validateName(existingPlayers: [existingPlayer])
        
        #expect(viewModel.nameError != nil)
    }
    
    @Test("Validate name - editing same player doesn't show duplicate error")
    func validateSamePlayerEdit() {
        let player = Player(name: "Test", rating: 3.0)
        let viewModel = PlayerViewModel(player: player)
        viewModel.name = "Test"
        
        viewModel.validateName(existingPlayers: [player])
        
        #expect(viewModel.nameError == nil)
    }
    
    @Test("Validate name - empty name clears error")
    func validateEmptyName() {
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = ""
        
        viewModel.validateName(existingPlayers: [])
        
        #expect(viewModel.nameError == nil)
    }
    
    // MARK: - Rating Validation Tests
    
    @Test("Validate rating - valid multiples of 0.25")
    @available(macOS 13.0, iOS 16.0, *)
    func validateValidRatings() async {
        let validRatings: [Float] = [2.0, 2.25, 2.5, 2.75, 3.0, 3.5, 4.0, 5.0]
        
        for rating in validRatings {
            let viewModel = PlayerViewModel(player: nil)
            viewModel.rating = rating
            
            viewModel.validateRating()
            
            #expect(viewModel.ratingError == nil, "Rating \(rating) should be valid")
        }
    }
    
    @Test("Validate rating - invalid ratings show error")
    @available(macOS 13.0, iOS 16.0, *)
    func validateInvalidRatings() async {
        let invalidRatings: [Float] = [2.1, 2.3, 2.6, 3.1, 3.33, 4.4]
        
        for rating in invalidRatings {
            let viewModel = PlayerViewModel(player: nil)
            viewModel.rating = rating
            
            viewModel.validateRating()
            
            #expect(viewModel.ratingError != nil, "Rating \(rating) should be invalid")
        }
    }
    
    @Test("Validate rating - nil rating clears error")
    func validateNilRating() {
        let viewModel = PlayerViewModel(player: nil)
        viewModel.rating = nil
        
        viewModel.validateRating()
        
        #expect(viewModel.ratingError == nil)
    }
    
    // MARK: - Form Validation Tests
    
    @Test("isValid - returns true for valid form")
    func isValidWithValidData() {
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = "Test Player"
        viewModel.rating = 3.5
        
        let isValid = viewModel.isValid(existingPlayers: [])
        
        #expect(isValid == true)
    }
    
    @Test("isValid - returns false for empty name")
    func isValidWithEmptyName() {
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = ""
        viewModel.rating = 3.5
        
        let isValid = viewModel.isValid(existingPlayers: [])
        
        #expect(isValid == false)
    }
    
    @Test("isValid - returns false for duplicate name")
    func isValidWithDuplicateName() {
        let existing = Player(name: "Existing", rating: 3.0)
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = "Existing"
        viewModel.rating = 3.5
        
        let isValid = viewModel.isValid(existingPlayers: [existing])
        
        #expect(isValid == false)
    }
    
    @Test("isValid - returns false for invalid rating")
    func isValidWithInvalidRating() {
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = "Test"
        viewModel.rating = 3.3  // Invalid (not multiple of 0.25)
        
        let isValid = viewModel.isValid(existingPlayers: [])
        
        #expect(isValid == false)
    }
    
    // MARK: - Save Tests
    
    @Test("Save creates new player when player is nil")
    @MainActor
    func saveCreatesNewPlayer() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Player.self,
            configurations: config
        )
        let context = container.mainContext
        
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = "New Player"
        viewModel.rating = 3.5
        
        var savedCalled = false
        viewModel.onSaved = { savedCalled = true }
        
        viewModel.savePlayer(modelContext: context)
        
        // Verify player was created
        let descriptor = FetchDescriptor<Player>()
        let players = try context.fetch(descriptor)
        
        #expect(players.count == 1)
        #expect(players.first?.name == "New Player")
        #expect(players.first?.rating == 3.5)
        #expect(savedCalled == true)
    }
    
    @Test("Save updates existing player")
    @MainActor
    func saveUpdatesExistingPlayer() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Player.self,
            configurations: config
        )
        let context = container.mainContext
        
        // Create existing player
        let player = Player(name: "Original", rating: 3.0)
        context.insert(player)
        try context.save()
        
        // Edit player
        let viewModel = PlayerViewModel(player: player)
        viewModel.name = "Updated"
        viewModel.rating = 4.0
        
        var savedCalled = false
        viewModel.onSaved = { savedCalled = true }
        
        viewModel.savePlayer(modelContext: context)
        
        // Verify player was updated
        #expect(player.name == "Updated")
        #expect(player.rating == 4.0)
        #expect(savedCalled == true)
    }
    
    @Test("Save does not save if rating is nil")
    @MainActor
    func saveWithNilRating() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Player.self,
            configurations: config
        )
        let context = container.mainContext
        
        let viewModel = PlayerViewModel(player: nil)
        viewModel.name = "Test"
        viewModel.rating = nil
        
        viewModel.savePlayer(modelContext: context)
        
        let descriptor = FetchDescriptor<Player>()
        let players = try context.fetch(descriptor)
        
        #expect(players.count == 0)
    }
}
