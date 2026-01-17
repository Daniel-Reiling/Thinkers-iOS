//
//  ReviewManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/15/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import SwiftKeychainWrapper
import StoreKit

class ReviewManager {

    static let shared = ReviewManager()

    private enum Config {
        static let requiredCaptureCount = 5
    }

    private var captureCount: Int {
        return KeychainWrapper.standard.integer(forKey: GlobalConstants.Keychain.noteCaptureCount) ?? 0
    }

    func checkForDisplayingReview() {
        if captureCount >= Config.requiredCaptureCount {
            #if DEBUG
            Logger.log(level: .debug, "Requirements met for requesting review.")
            #else
            Logger.log(level: .debug, "Asked SKStoreReviewController to requestReview().")
            SKStoreReviewController.requestReview()
            #endif
        }
    }
    
    func requestReview() {
        Logger.log(level: .debug, "Asked SKStoreReviewController to requestReview()")
        SKStoreReviewController.requestReview()
    }
}
