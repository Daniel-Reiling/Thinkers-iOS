//
//  AudioTools.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import AVKit
import Firebase

class AudioTools {

    // MARK: - Types
    enum AudioError: Error {
        case invalidURL
    }

    // MARK: - Static Methods
    static func getAudioClipNamed(_ name: String, completion: @escaping (Result<URL, Error>) -> Void) {

        // Check if the audio clip is already saved locally
        guard let audioPath = FileManager.audioDirectory?.appendingPathComponent(name) else {
            completion(.failure(AudioError.invalidURL))
            return
        }

        if FileManager.default.fileExists(atPath: audioPath.path) {

            // File already exist locally, no need to download
            completion(.success(audioPath))
            return
        }

        // If audio clip is not saved locally, download from Firebase Storage
        Server.storage.downloadAudioFile(withName: name, toFilePath: audioPath) { (result) in
            switch result {
            case .success(let url):
                completion(.success(url))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
