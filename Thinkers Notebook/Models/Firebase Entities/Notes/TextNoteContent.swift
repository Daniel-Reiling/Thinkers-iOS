//
//  TextNoteContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct TextNoteContent: NoteContent, DictDecodable {
    let schemaVersion = 1
    var text: ThinkersText
}

// MARK: - Decoding
extension TextNoteContent {

    static func decode(fromDict dict: [String: Any]) -> TextNoteContent? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> TextNoteContent? {
        do {
            guard let text = try ThinkersText.decode(fromDict: dict.subDict(FirebaseKeys.TextNoteContent.text)) else { return nil }
            return TextNoteContent(text: text)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension TextNoteContent {
    
    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.TextNoteContent.text: text.encode() as Any
    ]}
}
