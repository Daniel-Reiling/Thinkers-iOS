//
//  ThinkersFolder.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersFolder: FolderDisplayable {

    let schemaVersion = 1

    var documentID: String
    var parentID: String?
    var userID: String
    var name: String
    var description: String?
    var itemCount: Int?
    var created: Date
    var lastAccessed: Date
    var backgroundColor: FolderColor?
    var backgroundImageURL: String?
    var isShared: Bool
    var shortLink: String?

    // MARK: - Utils
    var shareableURL: URL? {
        if let shortLink = shortLink, let url = URL(string: shortLink) {
            return url
        } else if let url = ThinkersURL.sharableFolderURL(folderID: documentID) {
            return url
        } else {
            return nil
        }
    }
}

extension ThinkersFolder: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(documentID)
    }

    static func == (lhs: ThinkersFolder, rhs: ThinkersFolder) -> Bool {
        lhs.documentID == rhs.documentID
    }
}

// MARK: - Decoding
extension ThinkersFolder: FirebaseModel {
    
    static func decode(fromDict dict: [String: Any], documentID: String) -> ThinkersFolder? {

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

    private static func decodeSchemaVersion1(_ dict: [String: Any], _ documentID: String) -> ThinkersFolder? {
        do {
            let documentID = documentID
            let userID = try dict.string(FirebaseKeys.Folder.userID)
            let parentID = try dict.stringOptional(FirebaseKeys.Folder.parentID)
            let name = try dict.string(FirebaseKeys.Folder.name)
            let description = try dict.stringOptional(FirebaseKeys.Folder.description)
            let itemCount = try dict.intOptional(FirebaseKeys.Folder.itemCount)
            let created = try dict.date(FirebaseKeys.Folder.created)
            let lastAccessed = try dict.date(FirebaseKeys.Folder.lastAccessed)
            let backgroundColor = try dict.folderColorOptional(FirebaseKeys.Folder.backgroundColor)
            let backgroundImageURL = try dict.stringOptional(FirebaseKeys.Folder.backgroundImageURL)
            let isShared = try dict.bool(FirebaseKeys.Folder.isShared)
            let shortLink = try dict.stringOptional(FirebaseKeys.Folder.shortLink)

            return ThinkersFolder(documentID: documentID,
                                  parentID: parentID,
                                  userID: userID,
                                  name: name,
                                  description: description,
                                  itemCount: itemCount,
                                  created: created,
                                  lastAccessed: lastAccessed,
                                  backgroundColor: backgroundColor,
                                  backgroundImageURL: backgroundImageURL,
                                  isShared: isShared,
                                  shortLink: shortLink)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersFolder {
    
    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Folder.userID: userID,
        FirebaseKeys.Folder.parentID: parentID as Any,
        FirebaseKeys.Folder.name: name,
        FirebaseKeys.Folder.description: description as Any,
        FirebaseKeys.Folder.itemCount: itemCount as Any,
        FirebaseKeys.Folder.created: created,
        FirebaseKeys.Folder.lastAccessed: lastAccessed,
        FirebaseKeys.Folder.backgroundColor: backgroundColor?.rawValue as Any,
        FirebaseKeys.Folder.backgroundImageURL: backgroundImageURL as Any,
        FirebaseKeys.Folder.isShared: isShared,
        FirebaseKeys.Folder.shortLink: shortLink as Any
    ]}
}
