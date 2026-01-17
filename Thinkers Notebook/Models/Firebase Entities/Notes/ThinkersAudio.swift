//
//  ThinkersAudio.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersAudio: DictDecodable {

    let schemaVersion = 1

    var audio: String
    var thumbnail: String?
    var transcriptionText: String?
}

// MARK: - Decoding
extension ThinkersAudio {

    static func decode(fromDict dict: [String: Any]) -> ThinkersAudio? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersAudio? {
        do {
            let audio = try dict.string(FirebaseKeys.Audio.audio)
            let thumbnail = try dict.stringOptional(FirebaseKeys.Audio.thumbnail)
            let transcriptionText = try dict.stringOptional(FirebaseKeys.Audio.transcriptionText)
            return ThinkersAudio(audio: audio, thumbnail: thumbnail, transcriptionText: transcriptionText)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersAudio {
    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Audio.audio: audio,
        FirebaseKeys.Audio.thumbnail: thumbnail as Any,
        FirebaseKeys.Audio.transcriptionText: transcriptionText as Any
    ]}
}
