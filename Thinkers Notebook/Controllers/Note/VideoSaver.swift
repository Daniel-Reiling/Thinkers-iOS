//
//  VideoSaver.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Photos
import Foundation

class VideoSaver {
    func save(videoFileUrl: URL, completion: @escaping (Error?) -> Void) {
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: videoFileUrl)
        }, completionHandler: { _, error in
            DispatchQueue.main.async {
                completion(error)
            }
        })
    }
}
