//
//  ThinkersNoteContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersNoteContent: NoteContent, DictDecodable {
    let schemaVersion = 1
    var scans: [ThinkersScan]
}

// MARK: - Decoding
extension ThinkersNoteContent {
    typealias ObjectType = ThinkersNoteContent

    static func decode(fromDict dict: [String: Any]) -> ThinkersNoteContent? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersNoteContent? {
        do {
            let scans = try dict.dictArray(FirebaseKeys.Note.scans).compactMap({ ThinkersScan.decode(fromDict: $0) })
            return ThinkersNoteContent(scans: scans)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersNoteContent {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.ThinkersNoteContent.scans: scans.compactMap({ $0.encode() })
    ]}
}
