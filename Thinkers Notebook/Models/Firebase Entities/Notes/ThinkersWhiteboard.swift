//
//  ThinkersWhiteboard.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersWhiteboard: DictDecodable {

    let schemaVersion = 1

    var image: String
    var original: String
    var transcriptionText: String?
}

// MARK: - Decoding
extension ThinkersWhiteboard {

    static func decode(fromDict dict: [String: Any]) -> ThinkersWhiteboard? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersWhiteboard? {
        do {
            let image = try dict.string(FirebaseKeys.Whiteboard.image)
            let original = try dict.string(FirebaseKeys.Whiteboard.original)
            let transcriptionText = try dict.stringOptional(FirebaseKeys.Whiteboard.transcriptionText)
            return ThinkersWhiteboard(image: image, original: original, transcriptionText: transcriptionText)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersWhiteboard {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Whiteboard.image: image,
        FirebaseKeys.Whiteboard.original: original,
        FirebaseKeys.Whiteboard.transcriptionText: transcriptionText as Any
    ]}
}
