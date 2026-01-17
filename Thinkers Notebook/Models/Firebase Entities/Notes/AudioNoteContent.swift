//
//  AudioNoteContent.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct AudioNoteContent: NoteContent, DictDecodable {

    let schemaVersion = 1
    var audio: ThinkersAudio
}

// MARK: - Decoding
extension AudioNoteContent {

    static func decode(fromDict dict: [String: Any]) -> AudioNoteContent? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> AudioNoteContent? {
        do {
            guard let audio = try ThinkersAudio.decode(fromDict: dict.subDict(FirebaseKeys.AudioNoteContent.audio)) else { return nil }
            return AudioNoteContent(audio: audio)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension AudioNoteContent {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.AudioNoteContent.audio: audio.encode() as Any
    ]}
}
