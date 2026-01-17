//
//  PhotoNoteContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct PhotoNoteContent: NoteContent, DictDecodable {
    let schemaVersion = 1
    var photos: [ThinkersPhoto]
}

// MARK: - Decoding
extension PhotoNoteContent {

    static func decode(fromDict dict: [String: Any]) -> PhotoNoteContent? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> PhotoNoteContent? {
        do {
            let photos = try dict.dictArray(FirebaseKeys.PhotoNoteContent.photos).compactMap({ ThinkersPhoto.decode(fromDict: $0) })
            return PhotoNoteContent(photos: photos)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension PhotoNoteContent {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.PhotoNoteContent.photos: photos.compactMap({ $0.encode() })
    ]}
}
