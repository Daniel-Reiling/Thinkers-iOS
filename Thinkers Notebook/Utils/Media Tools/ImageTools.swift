//
//  ImageTools.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit
import Kingfisher
import FirebaseStorage

class ImageTools {

    // MARK: - Types
    enum ImageToolingError: Error {
        case imageNotFound

        var localizedDescription: String {
            switch self {
            case .imageNotFound: return "Could not find image in cache or download from the web."
            }
        }
    }

    // MARK: - Static Methods

    /// Upload new image to Firebase Storage and cache using Kingfisher
    static func uploadAndCacheNewImage(_ image: UIImage, fileMetadata metadata: FileMetadata?) -> String? {
        guard let newName = Server.storage.uploadImage(image, ofType: .noteImage, withMetadata: metadata, completion: nil) else { return nil }
        saveImageToDocuments(image: image, withName: newName)
        return newName
    }

    // Remove image with name from firebase storeage
    static func removeImageWithName(_ name: String) {
        let imagePath = "\(FirebaseKeys.Storage.userContent)/\(UserManager.userID)/\(FirebaseKeys.Storage.image)/\(name)"
        Storage.storage().reference(withPath: imagePath).delete(completion: nil)
    }

    /// Get image using name from local storge if available and FB Storage if image is not cached
    static func getImageWithName(_ imageName: String, completion: @escaping (Result<UIImage, Error>) -> Void) {

        // Generate image local file URL
        guard let fileURL = FileManager.imageDirectory?.appendingPathComponent(imageName) else { return }

        // Check local storage
        if FileManager.default.fileExists(atPath: fileURL.path) {
            if let image = UIImage(contentsOfFile: fileURL.path) {
                completion(.success(image))
            } else {
                completion(.failure(ImageToolingError.imageNotFound))
            }
        } else {

            // If not in local storage, we need to download the image and place in local storage
            // File is not in local storage, download file from Firebase Storage and write to file, then continue
            let storageReferencePath = "\(FirebaseKeys.Storage.userContent)/\(UserManager.userID)/\(FirebaseKeys.Storage.image)/\(imageName)"
            Storage.storage().reference(withPath: storageReferencePath).write(toFile: fileURL) { (url, error) in
                guard error == nil else {
                    Logger.log(level: .debug, "Could not download image from Firebase Storage due to reason: \(error!.localizedDescription)")
                    completion(.failure(ImageToolingError.imageNotFound))
                    return
                }

                guard let url = url else {
                    Logger.log(level: .debug, "Could not download image from Firebase Storage")
                    completion(.failure(ImageToolingError.imageNotFound))
                    return
                }

                guard let image = UIImage(contentsOfFile: url.path) else {
                    completion(.failure(ImageToolingError.imageNotFound))
                    return
                }

                completion(.success(image))
            }

        }
    }

    static func getImages(with names: [String], completion: @escaping (Result<[UIImage], Error>) -> Void) {

        var images: [UIImage] = []
        let group = DispatchGroup()

        for name in names {
            group.enter()
            ImageTools.getImageWithName(name) { result in
                switch result {
                case .failure(let error):
                    Logger.log(level: .error, "Could not access image \(name). \(error.localizedDescription)")
                case .success(let image):
                    images.append(image)
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            completion(.success(images))
        }
    }
}

// MARK: - Documents Directory Interaction
extension ImageTools {

    static func saveImageToDocuments(image: UIImage, withName name: String) {
        if let filePath = FileManager.imageDirectory?.appendingPathComponent(name) {
            if let imageData = image.jpegData(compressionQuality: 0.5) {
                do {
                    try imageData.write(to: filePath)
                } catch let error {
                    Logger.log(level: .warn, "Could not write image to documents directory due to reason: \(error.localizedDescription)")
                }
            }
        }
    }

    static func getImageFromDocuments(withName name: String) -> UIImage? {
        if let filePath = FileManager.imageDirectory?.appendingPathComponent(name) {
            return UIImage(contentsOfFile: filePath.path)
        }
        return nil
    }

    static func downsizeLargeImage(_ image: UIImage) -> UIImage {

        // Figure out the correct amount to downsize the image by
        let currentMultipliedSize = image.size.width * image.size.height
        let targetMultipliedSize: CGFloat = 1920 * 1080

        let scaleFactor = targetMultipliedSize / currentMultipliedSize

        print("CURRENT: \(currentMultipliedSize)")
        print("Target: \(targetMultipliedSize)")
        print("Scale factor: \(scaleFactor)")

        if scaleFactor < 1.0 {
            return image.scale(by: scaleFactor)
        } else {
            return image
        }
    }
}

// MARK: - Version 2 tag recognition
extension ImageTools {

    enum ClearTagImagePixelValue {
        static let notes = 13983693
        static let ideas = 14570820
        static let refinement = 14582760
        static let share = 14201492
        static let noQR = 97807200
        static let whiteSquare = 14688000
    }

    func recognizeTags(fromImages images: [UIImage]) -> [String] {

        var tags = Set<String>()
        for image in images {
            if let resizedImage = image.resizeImageUsingVImage(size: CGSize(width: 2700, height: 1800)) {
                let pageTags = recognizeTags(image: resizedImage)
                pageTags.forEach({ tags.insert($0) })
            }
        }

        return Array(tags)
    }

    private func recognizeTags(image: UIImage) -> [String] {

        var tags = ["O", "O", "O", "O"]

        if ClearTagImagePixelValue.whiteSquare - increaseContrast(cropBottomImage(image: image)).pixelData() > 30000 {
            tags[0] = "X"
        }
        if ClearTagImagePixelValue.whiteSquare - increaseContrast(cropBottomImage1(image: image)).pixelData() > 30000 {
            tags[1] = "X"
        }
        if ClearTagImagePixelValue.whiteSquare - increaseContrast(cropBottomImage2(image: image)).pixelData() > 30000 {
            tags[2] = "X"
        }
        if ClearTagImagePixelValue.whiteSquare - increaseContrast(cropBottomImage3(image: image)).pixelData() > 30000 {
            tags[3] = "X"
        }

        var returnTags: [String] = []
        for (index, value) in tags.enumerated() where value == "X" {
            switch index {
            case 0: returnTags.append("Notes")
            case 1: returnTags.append("Ideas")
            case 2: returnTags.append("Refinement")
            case 3: returnTags.append("Share")
            default: break
            }
        }

        return returnTags
    }

    private func cropBottomImage(image: UIImage) -> UIImage {
        let rect = CGRect(x: image.size.width/1.8 + 160, y: image.size.height - 220, width: 120, height: 120)
        return cropImage(image: image, toRect: rect)
    }

    func cropBottomImage1(image: UIImage) -> UIImage {
        let rect = CGRect(x: image.size.width/1.8 + 310, y: image.size.height - 220, width: 120, height: 120)
        return cropImage(image: image, toRect: rect)
    }

    func cropBottomImage2(image: UIImage) -> UIImage {
        let rect = CGRect(x: image.size.width/1.8 + 460, y: image.size.height - 220, width: 120, height: 120)
        return cropImage(image: image, toRect: rect)
    }

    func cropBottomImage3(image: UIImage) -> UIImage {
        let rect = CGRect(x: image.size.width/1.8 + 610, y: image.size.height - 220, width: 120, height: 120)
        return cropImage(image: image, toRect: rect)
    }

    func increaseContrast(_ image: UIImage) -> UIImage {
        let inputImage = CIImage(image: image)!
        let outputImage = inputImage.applyingFilter("CIColorControls", parameters: ["inputContrast": 7, "inputBrightness": 3])

        let context = CIContext(options: nil)
        let img = context.createCGImage(outputImage, from: outputImage.extent)!
        return UIImage(cgImage: img)
    }

    func increaseContrast1(_ image: UIImage) -> UIImage {
        let inputImage = CIImage(image: image)!
        let outputImage = inputImage.applyingFilter("CIColorControls", parameters: ["inputSaturation": 0, "inputBrightness": 0.6])

        let context = CIContext(options: nil)
        let img = context.createCGImage(outputImage, from: outputImage.extent)!
        return UIImage(cgImage: img)
    }

    func cropImage(image: UIImage, toRect rect: CGRect) -> UIImage {
        let imageRef: CGImage = image.cgImage!.cropping(to: rect)!
        let croppedImage: UIImage = UIImage(cgImage: imageRef)
        return croppedImage
    }

}
