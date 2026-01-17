//
//  Logger.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/15/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseAnalytics
import Foundation
import Mixpanel

enum LogLevel: String {
    /// Highly detailed information of a context
    case debug

    /// Summary information of a context
    case info

    /// User driven interactions such as button taps, view transitions, selecting a cell
    case event

    /// An error occurred but it is recoverable
    case warn

    /// A non-recoverable error occurred
    case error
}

/// Logger to handle logging all inforation to the user and to OSLog (eventually 🙃)
class Logger {

    // MARK: - Public Methods
    static func error(_ error: Error) {
        log(level: .error, error.localizedDescription)
    }

    static func log(level: LogLevel, _ message: String) {
        #if DEBUG
        print("\(emoji(level)) \(level.rawValue): \(message)")
        #endif
    }

    static func event(_ event: LoggingEvent, parameters: [String: String]? = nil) {
        #if DEBUG
        log(level: .event, event.rawValue)
        #else
        Analytics.logEvent(event.rawValue, parameters: parameters)
        Mixpanel.mainInstance().track(event: event.rawValue, properties: parameters)
        #endif
    }

    static func emoji(_ level: LogLevel) -> String {
        switch level {
        case .debug: return "🥱"
        case .info: return "📝"
        case .event: return "🤺"
        case .warn: return "🤯"
        case .error: return "🚨"
        }
    }
}
