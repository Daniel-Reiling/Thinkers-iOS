//
//  VideoTools.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import AVKit

class VideoTools {

    // MARK: - Types
    enum VideoError: Error {
        case invalidURL
    }

    // MARK: - Static Methods

    /// Converts given video to MP4 file type and saves at given path in documents directory
    ///
    /// - Parameters:
    ///     - videoURL: Current video URL
    ///     - newPath: Path to save converted video
    ///     - completionHandler: Completion to handle URL/Error
    static func convertVideo(at videoURL: URL, toFile fileName: String, completionHandler: ((URL?, Error?) -> Void)?) {

        let avAsset = AVURLAsset(url: videoURL, options: nil)

        // Create Export session
        guard let exportSession = AVAssetExportSession(asset: avAsset, presetName: AVAssetExportPresetPassthrough) else {
            completionHandler?(nil, nil)
            return
        }

        // Creating path to save the converted video
        guard let filePath = FileManager.videoDirectory?.appendingPathComponent("\(fileName)") else {
            completionHandler?(nil, nil)
            return
        }

        print(filePath.absoluteString)

        // Check if the file already exists then remove the previous file
        if FileManager.default.fileExists(atPath: filePath.path) {
            do {
                try FileManager.default.removeItem(at: filePath)
            } catch {
                completionHandler?(nil, error)
            }
        }

        exportSession.outputURL = filePath
        exportSession.outputFileType = AVFileType.mp4
        exportSession.shouldOptimizeForNetworkUse = true

        let start = CMTimeMakeWithSeconds(0.0, preferredTimescale: 0)
        let range = CMTimeRangeMake(start: start, duration: avAsset.duration)
        exportSession.timeRange = range

        exportSession.exportAsynchronously {
            switch exportSession.status {
            case .failed: completionHandler?(nil, exportSession.error)
            case .cancelled: completionHandler?(nil, nil)
            case .completed: completionHandler?(exportSession.outputURL, nil)
            default: break
            }
        }
    }

    static func getVideoClipNamed(_ name: String, completion: @escaping (Result<URL, Error>) -> Void) {

        // Check if the video clip is already saved locally
        guard let videoPath = FileManager.videoDirectory?.appendingPathComponent(name) else {
            completion(.failure(VideoError.invalidURL))
            return
        }

        print(videoPath.path)

        if FileManager.default.fileExists(atPath: videoPath.path) {
            // File already exist locally, no need to download
            completion(.success(videoPath))
            return
        }

        // If video clip is not saved locally, download from Firebase Storage
        Server.storage.downloadVideoFile(withName: name, toFilePath: videoPath) { (result) in
            switch result {
            case .success(let url):
                completion(.success(url))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
