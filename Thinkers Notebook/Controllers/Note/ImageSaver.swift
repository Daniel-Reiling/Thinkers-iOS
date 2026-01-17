//
//  ImageSaver.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

class ImageSaver: NSObject {

    var saveCompletion: ((Error?) -> Void)?

    func writeToPhotoAlbum(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(saveError), nil)
    }

    @objc func saveError(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        saveCompletion?(error)
    }
}
