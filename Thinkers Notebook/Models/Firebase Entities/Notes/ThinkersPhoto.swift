//
//  ThinkersPhoto.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersPhoto: DictDecodable {

    let schemaVersion = 1

    var image: String
    var original: String
}

// MARK: - Decoding
extension ThinkersPhoto {

    static func decode(fromDict dict: [String: Any]) -> ThinkersPhoto? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersPhoto? {
        do {
            let image = try dict.string(FirebaseKeys.Photo.image)
            let original = try dict.string(FirebaseKeys.Photo.original)
            return ThinkersPhoto(image: image, original: original)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersPhoto {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Scan.image: image,
        FirebaseKeys.Scan.original: original
    ]}
}
