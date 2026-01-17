//
//  WhiteboardNoteContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct WhiteboardNoteContent: NoteContent, DictDecodable {
    let schemaVersion = 1
    var whiteboards: [ThinkersWhiteboard]
}

// MARK: - Decoding
extension WhiteboardNoteContent {

    static func decode(fromDict dict: [String: Any]) -> WhiteboardNoteContent? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> WhiteboardNoteContent? {
        do {
            let whiteboards = try dict.dictArray(FirebaseKeys.WhiteboardNoteContent.whiteboards).compactMap({ ThinkersWhiteboard.decode(fromDict: $0) })
            return WhiteboardNoteContent(whiteboards: whiteboards)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension WhiteboardNoteContent {
    
    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.WhiteboardNoteContent.whiteboards: whiteboards.compactMap({ $0.encode() })
    ]}
}
