//
//  ThinkersUser.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseAuth

struct ThinkersUser {

    let schemaVersion = 1

    var userID: String
    var name: String
    var email: String
    var imageURL: String?
    var tags: [String]
    var pushNotificationToken: String?
    var accountType: AccountType
    var nextRenewalDate: Date?
    var renewalFrequency: Int?
    var platform: String = "ios"
}

extension ThinkersUser {
    static func createNewUser(fromFirebaseUser user: User, overridingComponents: UserCreationOverridingComponents) -> ThinkersUser {
        let newUser = ThinkersUser(userID: user.uid,
                                   name: overridingComponents.name ?? user.displayName ?? "",
                                   email: overridingComponents.email ?? user.email ?? "",
                                   imageURL: overridingComponents.imageURL ?? user.photoURL?.absoluteString,
                                   tags: [],
                                   pushNotificationToken: "",
                                   accountType: .free,
                                   nextRenewalDate: nil,
                                   renewalFrequency: nil)
        return newUser
    }
}

extension ThinkersUser: FirebaseModel {

    static func decode(fromDict dict: [String: Any], documentID: String) -> ThinkersUser? {

        // If schemaVersion does not exist attempt to decode for first schema version
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else {
            return decodeSchemaVersion1(dict, documentID)
        }

        // Decode note based on which schema version is present
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict, documentID)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any], _ documentID: String) -> ThinkersUser? {
        
        do {

            let userID = documentID
            let name = try dict.string(FirebaseKeys.User.name)
            let email = try dict.string(FirebaseKeys.User.email)
            let imageURL = try dict.stringOptional(FirebaseKeys.User.imageURL)
            let tags = try dict.stringArray(FirebaseKeys.User.tags)
            let pushNotificationToken = try dict.stringOptional(FirebaseKeys.User.pushNotificationToken)
            let accountType = try dict.accountType(FirebaseKeys.User.accountType)
            let nextRenewalDate = try dict.dateOptional(FirebaseKeys.User.nextRenewalDate)
            let renewalFrequency = try dict.intOptional(FirebaseKeys.User.renewalFrequency)

            return ThinkersUser(userID: userID,
                                name: name,
                                email: email,
                                imageURL: imageURL,
                                tags: tags,
                                pushNotificationToken: pushNotificationToken,
                                accountType: accountType,
                                nextRenewalDate: nextRenewalDate,
                                renewalFrequency: renewalFrequency)
        } catch { return nil }
    }

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.User.name: name,
        FirebaseKeys.User.email: email,
        FirebaseKeys.User.imageURL: imageURL as Any,
        FirebaseKeys.User.tags: tags,
        FirebaseKeys.User.pushNotificationToken: pushNotificationToken as Any,
        FirebaseKeys.User.accountType: accountType.rawValue,
        FirebaseKeys.User.nextRenewalDate: nextRenewalDate as Any,
        FirebaseKeys.User.renewalFrequency: renewalFrequency as Any,
        FirebaseKeys.User.platform: platform
    ]}
}
