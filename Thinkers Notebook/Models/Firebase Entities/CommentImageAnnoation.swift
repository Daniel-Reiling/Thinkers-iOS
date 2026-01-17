//
//  CommentImageAnnoation.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct CommentImageAnnoation {

    let schemaVersion = 1

    var imageIndex: Int
    var xPosition: Double
    var yPosition: Double
}

extension CommentImageAnnoation: DictDecodable {

    static func decode(fromDict dict: [String: Any]) -> CommentImageAnnoation? {

        // If schemaVersion does not exist attempt to decode for first schema version
        let schemaVersion = (dict[FirebaseKeys.schemaVersion] as? Int) ?? 0

        // Decode note based on which schema version is present
        switch schemaVersion {
        case 0, 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> CommentImageAnnoation? {
        do {
            let imageIndex = try dict.int(FirebaseKeys.CommentImageAnnoation.imageIndex)
            let xPosition = try dict.double(FirebaseKeys.CommentImageAnnoation.xPosition)
            let yPosition = try dict.double(FirebaseKeys.CommentImageAnnoation.yPosition)
            return CommentImageAnnoation(imageIndex: imageIndex, xPosition: xPosition, yPosition: yPosition)
        } catch { return nil }
    }

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.CommentImageAnnoation.imageIndex: imageIndex,
        FirebaseKeys.CommentImageAnnoation.xPosition: xPosition,
        FirebaseKeys.CommentImageAnnoation.yPosition: yPosition
    ]}
}
