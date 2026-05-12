//
//  DebugUtils.swift
//  Blind
//
//  Created by Alex on 03.04.2026.
//

import os
import Foundation

public final class SignPoster: Sendable {
    private let logger: Logger
    private let signposter: OSSignposter
    
    public init(logger: Logger) {
        self.logger = logger
        self.signposter = OSSignposter(logger: logger)
    }
    
    public func measure<T>(_ action: @autoclosure () throws -> T, name: StaticString) rethrows -> T {
        let signpostID = signposter.makeSignpostID()
        let state = signposter.beginInterval(name, id: signpostID)
        let result = try action()
        signposter.endInterval(name, state)
        return result
    }
    
    // For async operations
    public func measure<T>(_ action: @autoclosure () async throws -> T, name: StaticString) async rethrows -> T {
        let signpostID = signposter.makeSignpostID()
        let state = signposter.beginInterval(name, id: signpostID)
        let result = try await action()
        signposter.endInterval(name, state)
        return result
    }
    
    // Emit a point-in-time event (shows in Points of Interest)
    public func event(_ name: StaticString, _ message: String = "") {
        let signpostID = signposter.makeSignpostID()
        signposter.emitEvent(name, id: signpostID, "\(message)")
    }
}

extension Logger {
    private static let subsystem = Bundle.main.bundleIdentifier!
    static let data = Logger(subsystem: subsystem, category: "Data")
}
