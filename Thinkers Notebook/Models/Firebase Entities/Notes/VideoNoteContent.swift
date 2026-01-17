//
//  VideoNoteContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct VideoNoteContent: NoteContent, DictDecodable {

    let schemaVersion = 1
    var video: ThinkersVideo
}

// MARK: - Decoding
extension VideoNoteContent {
    
    static func decode(fromDict dict: [String: Any]) -> VideoNoteContent? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> VideoNoteContent? {
        do {
            guard let video = try ThinkersVideo.decode(fromDict: dict.subDict(FirebaseKeys.VideoNoteContent.video)) else { return nil }
            return VideoNoteContent(video: video)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension VideoNoteContent {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.VideoNoteContent.video: video.encode() as Any
    ]}
}
