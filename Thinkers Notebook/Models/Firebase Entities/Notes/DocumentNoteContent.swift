//
//  DocumentNoteContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct DocumentNoteContent: NoteContent, DictDecodable {
    let schemaVersion = 1
    var documents: [ThinkersDocument]
}

// MARK: - Decoding
extension DocumentNoteContent {

    static func decode(fromDict dict: [String: Any]) -> DocumentNoteContent? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> DocumentNoteContent? {
        do {
            let documents = try dict.dictArray(FirebaseKeys.DocumentNoteContent.documents).compactMap({ ThinkersDocument.decode(fromDict: $0) })
            return DocumentNoteContent(documents: documents)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension DocumentNoteContent {
    
    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.DocumentNoteContent.documents: documents.compactMap({ $0.encode() })
    ]}
}
