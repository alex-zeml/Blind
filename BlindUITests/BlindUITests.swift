//
//  BlindUITests.swift
//  BlindUITests
//
//  Created by Alex on 09.04.2026.
//

import XCTest

final class BlindUITests: XCTestCase {

    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments.append("--uitesting")
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
    }

    @MainActor
    func testCreatePlayers() throws {
        // Navigate to Players screen
        let playersButton = app.buttons["Players"]
        XCTAssert(playersButton.waitForExistence(timeout: 2), "Players button should exist")
        playersButton.tap()
        
        // Tap add player button
        let addPlayerButton = app.buttons["plus"]
        XCTAssert(addPlayerButton.waitForExistence(timeout: 2), "Add player button should exist")
        addPlayerButton.tap()
        
        // Verify save button is initially disabled
        let saveButton = app.buttons["Save"]
        XCTAssert(saveButton.waitForExistence(timeout: 2), "Save button should exist")
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled initially")
        
        // Enter player name
        let nameField = app.textFields["name"]
        XCTAssert(nameField.waitForExistence(timeout: 2), "Name field should exist")
        nameField.tap()
        nameField.typeText("test player")
        
        // Save button should still be disabled (missing rating)
        XCTAssertFalse(saveButton.isEnabled, "Save button should be disabled without rating")
        
        // Enter rating
        let ratingField = app.textFields["rating"]
        XCTAssert(ratingField.waitForExistence(timeout: 2), "Rating field should exist")
        ratingField.tap()
        ratingField.typeText("3.5")
        
        // Now save button should be enabled
        XCTAssert(saveButton.isEnabled, "Save button should be enabled with valid data")
        saveButton.tap()
        
        // Wait for navigation back to players list
        // Look for the new player in the list using its accessibility identifier
        let newPlayer = app.staticTexts["test player"]
        XCTAssert(newPlayer.waitForExistence(timeout: 3), "New player should appear in the list")
    }
 
}
