//
//  ThinkersScan.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersScan: DictDecodable {

    let schemaVersion = 1

    var image: String
    var original: String?
    var transcriptionText: String?
}

// MARK: - Decoding
extension ThinkersScan {

    static func decode(fromDict dict: [String: Any]) -> ThinkersScan? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else {
            return decodeSchemaVersion1(dict)
        }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersScan? {
        do {
            let image = try dict.string(FirebaseKeys.Scan.image)
            let original = try dict.stringOptional(FirebaseKeys.Scan.original)
            let transcriptionText = try dict.stringOptional(FirebaseKeys.Scan.transcriptionText)
            return ThinkersScan(image: image, original: original, transcriptionText: transcriptionText)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersScan {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Scan.image: image,
        FirebaseKeys.Scan.original: original as Any,
        FirebaseKeys.Scan.transcriptionText: transcriptionText as Any
    ]}
}
