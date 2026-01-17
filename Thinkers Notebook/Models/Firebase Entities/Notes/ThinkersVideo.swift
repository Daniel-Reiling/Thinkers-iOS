//
//  ThinkersVideo.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersVideo: DictDecodable {

    let schemaVersion = 1

    var video: String
    var thumbnail: String?
    var transcriptionText: String?

    // MARK: - Public Methods
    mutating func setThumbnailPath(newPath: String) {
        self.thumbnail = newPath
    }
}

// MARK: - Decoding
extension ThinkersVideo {

    static func decode(fromDict dict: [String: Any]) -> ThinkersVideo? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersVideo? {
        do {
            let video = try dict.string(FirebaseKeys.Video.video)
            let thumbnail = try dict.stringOptional(FirebaseKeys.Video.thumbnail)
            let transcriptionText = try dict.stringOptional(FirebaseKeys.Video.transcriptionText)
            return ThinkersVideo(video: video, thumbnail: thumbnail, transcriptionText: transcriptionText)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersVideo {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Video.video: video,
        FirebaseKeys.Video.thumbnail: thumbnail as Any,
        FirebaseKeys.Video.transcriptionText: transcriptionText as Any
    ]}
}
