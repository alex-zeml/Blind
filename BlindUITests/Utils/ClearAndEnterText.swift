//
//  ClearAndEnterText.swift
//  Blind
//
//  Created by Alex on 09.04.2026.
//

import XCUIAutomation

extension XCUIElement {
    func clearAndEnterText(_ text: String) {
        guard let current = value as? String else { return }
        tap()
        let delete = String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count)
        typeText(delete)
        typeText(text)
    }
}
