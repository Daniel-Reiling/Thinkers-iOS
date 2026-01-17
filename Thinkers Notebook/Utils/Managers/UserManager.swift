//
//  UserManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/7/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseAuth
import FirebaseFirestore
import Foundation
import UIKit

class UserManager {

    // MARK: - Firebase Properties
    static var userID: String {
        Auth.auth().currentUser?.uid ?? ""
    }

    static var firebaseEmail: String? {
        Auth.auth().currentUser?.email
    }

    static var firebaseName: String? {
        Auth.auth().currentUser?.displayName
    }

    static var firebaseImageURL: String? {
        Auth.auth().currentUser?.photoURL?.absoluteString
    }

    // MARK: - Convience Properties
    static var isLoggedIn: Bool {
        !(Auth.auth().currentUser == nil)
    }

    // MARK: - Public Methods
    static func syncUserSettings() {
        syncSubscriptionStatus()
        syncPlatform()
    }

    private static func syncSubscriptionStatus() {
        DispatchQueue.global(qos: .utility).async {
            // Check with RevenueCat if user is subscribed
            SubscriptionManager.isSubscribed { isSub in
                Firestore.firestore().collection(FirebaseKeys.Collections.users).document(UserManager.userID).updateData([
                    // Update status in Firestore
                    FirebaseKeys.User.accountType: isSub ? AccountType.subscribed.rawValue : AccountType.free.rawValue
                ])
            }
        }
    }

    private static func syncPlatform() {
        Firestore.firestore().collection(FirebaseKeys.Collections.users).document(UserManager.userID).updateData([
            FirebaseKeys.User.platform: "ios"
        ])
    }
}
