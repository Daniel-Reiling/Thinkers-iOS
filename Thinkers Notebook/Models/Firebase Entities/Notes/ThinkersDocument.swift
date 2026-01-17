//
//  ThinkersDocument.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersDocument: DictDecodable {

    let schemaVersion = 1

    var image: String
    var original: String
    var transcriptionText: String?
}

// MARK: - Decoding
extension ThinkersDocument {

    static func decode(fromDict dict: [String: Any]) -> ThinkersDocument? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersDocument? {
        do {
            let image = try dict.string(FirebaseKeys.Document.image)
            let original = try dict.string(FirebaseKeys.Document.original)
            let transcriptionText = try dict.stringOptional(FirebaseKeys.Document.transcriptionText)
            return ThinkersDocument(image: image, original: original, transcriptionText: transcriptionText)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersDocument {
    
    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Document.image: image,
        FirebaseKeys.Document.original: original,
        FirebaseKeys.Document.transcriptionText: transcriptionText as Any
    ]}
}
