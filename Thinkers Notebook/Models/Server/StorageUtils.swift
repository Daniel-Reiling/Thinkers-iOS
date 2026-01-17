//
//  StorageUtils.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseStorage
import AVKit

class StorageUtils {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.queuedUploads, defaultValue: [])
        static var queuedUploads: [String]
    }

    // MARK: - Types
    enum StorageError: Error {
        case unknown
    }

    enum FileType {
        case profile
        case folderBackground
        case noteImage
        case noteAudio
        case noteVideo
    }

    typealias FileUploadCompletion = (Result<String, Error>) -> Void
    typealias FileDownoadCompletion = (Result<URL, Error>) -> Void

    // MARK: - Private Proerties
    private let userID: String
    private let storage = Storage.storage()

    // MARK: - Initializers
    init(userID: String) {
        self.userID = userID
    }

    // MARK: - Private Methods
    private func pathForFileType(_ type: FileType, fileName: String) -> String {
        switch type {
        case .profile: return "\(FirebaseKeys.Storage.userContent)/\(userID)/\(FirebaseKeys.Storage.profileImages)/\(fileName)"
        case .folderBackground: return "\(FirebaseKeys.Storage.userContent)/\(userID)/\(FirebaseKeys.Storage.folderImages)/\(fileName)"
        case .noteImage: return "\(FirebaseKeys.Storage.userContent)/\(userID)/\(FirebaseKeys.Storage.image)/\(fileName)"
        case .noteAudio: return "\(FirebaseKeys.Storage.userContent)/\(userID)/\(FirebaseKeys.Storage.audio)/\(fileName)"
        case .noteVideo: return "\(FirebaseKeys.Storage.userContent)/\(userID)/\(FirebaseKeys.Storage.video)/\(fileName)"
        }
    }
}

// MARK: - Image Uploading
extension StorageUtils {

    /// Uploads new image to Firebase Storage
    ///
    /// - Parameters:
    ///     - image: Image to upload
    ///     - type: Type of image to upload (profile image, folder background, etc..)
    ///     - completion: Completion to obtain resulting image URL or error.
    ///
    /// - Returns: Image name
    @discardableResult
    func uploadImage(_ image: UIImage,
                     ofType type: FileType,
                     withMetadata metadata: FileMetadata?,
                     completion: FileUploadCompletion?) -> String? {
        
        

        let imageName = "\(UUID().uuidString).jpg"
        let imagePath = pathForFileType(type, fileName: imageName)
        
        print("ONE \(imageName)")

        let uploadMetadata = StorageMetadata()
        uploadMetadata.contentType = "image/jpeg"
        uploadMetadata.customMetadata = metadata?.encoded
    

        guard let data = image.jpegData(compressionQuality: 0.5) ?? image.pngData() else {
            print("ERROR TWO \(imageName)")
            completion?(.failure(StorageError.unknown))
            return nil
        }

        let imageReference = Storage.storage().reference(withPath: imagePath)
        imageReference.putData(data, metadata: uploadMetadata) { metaData, error in

            if let error = error {
                Logger.log(level: .warn, "Could not upload image due to error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion?(.failure(StorageError.unknown))
                }
            }

            guard metaData != nil else {
                Logger.log(level: .warn, "Could not upload image to storage")
                DispatchQueue.main.async {
                    completion?(.failure(StorageError.unknown))
                }
                return
            }

            Logger.log(level: .info, "Success: Uploaded image \(imageName) to Firebase Storage.")

            // Remove task from upload queue

            imageReference.downloadURL { url, error in
                guard let url = url, error == nil else {
                    DispatchQueue.main.async {
                        completion?(.failure(StorageError.unknown))
                    }
                    return
                }

                completion?(.success(url.absoluteString))
            }
        }

        return imageName
    }

    func uploadRandomImageForTesting(_ image: UIImage) {

        let imageName = "\(Date().timeIntervalSince1970).jpg"

        let uploadMetadata = StorageMetadata()
        uploadMetadata.contentType = "image/jpeg"

        guard let data = image.jpegData(compressionQuality: 0.5) else {
            return
        }

        storage.reference(withPath: "/test-images/\(imageName)").putData(data)
    }

    /// Uploads new audio file to Firebase Storage
    ///
    /// - Parameters:
    ///     - audioFileURL: Local file url of audio file to upload to Firebase
    ///     - completion: Completion to obtain resulting audio URL or error.
    ///
    /// - Returns: Image name
    func uploadAudioClip(_ audioFileURL: URL,
                         audioClipName: String,
                         metadata: FileMetadata?,
                         completion: FileUploadCompletion?) {

        let remoteAudioPath = pathForFileType(.noteAudio, fileName: audioClipName)

        let uploadMetadata = StorageMetadata()
        uploadMetadata.contentType = "audio/m4a"
        uploadMetadata.customMetadata = metadata?.encoded

        // Upload data contents to firebase
        let audioReference = Storage.storage().reference(withPath: remoteAudioPath)
        audioReference.putFile(from: audioFileURL, metadata: uploadMetadata) { (storageMetadata, error) in

            guard storageMetadata != nil, error == nil else {
                completion?(.failure(StorageError.unknown))
                return
            }

            audioReference.downloadURL { (url, error) in

                if let error = error {
                    completion?(.failure(error))
                    return
                }

                guard let url = url else {
                    completion?(.failure(StorageError.unknown))
                    return
                }

                completion?(.success(url.absoluteString))
            }
        }
    }

    /// Uploads new video file to Firebase Storage
    ///
    /// - Parameters:
    ///     - videoFileURL: Local file url of video file to upload to Firebase
    ///     - completion: Completion to obtain resulting audio URL or error.
    ///
    /// - Returns: Image name
    @discardableResult
    func uploadVideoClip(_ videoFileURL: URL,
                         withName videoClipName: String,
                         metadata: FileMetadata?,
                         completion: FileUploadCompletion?) -> String? {

        let remoteVideoPath = pathForFileType(.noteVideo, fileName: videoClipName)
        
        let uploadMetadata = StorageMetadata()
        uploadMetadata.contentType = "video/mp4"
        uploadMetadata.customMetadata = metadata?.encoded

        // Upload data contents to firebase
        let videoReference = Storage.storage().reference(withPath: remoteVideoPath)
        videoReference.putFile(from: videoFileURL, metadata: uploadMetadata) { (storageMetadata, error) in

            guard storageMetadata != nil, error == nil else {
                DispatchQueue.main.async {
                   completion?(.failure(StorageError.unknown))
                }
                return
            }

            videoReference.downloadURL { (url, error) in

                if let error = error {
                    completion?(.failure(error))
                    return
                }

                guard let url = url else {
                    completion?(.failure(StorageError.unknown))
                    return
                }

                completion?(.success(url.absoluteString))
            }
        }

        return videoClipName
    }
}

extension StorageUtils {

    func downloadAudioFile(withName name: String, toFilePath destination: URL, completion: @escaping FileDownoadCompletion) {

        let audioPath = pathForFileType(.noteAudio, fileName: name)

        Storage.storage().reference(withPath: audioPath).write(toFile: destination) { (url, error) in

            guard let url = url, error == nil else {
                completion(.failure(StorageError.unknown))
                return
            }

            completion(.success(url))
        }
    }

    func downloadVideoFile(withName name: String, toFilePath destination: URL, completion: @escaping FileDownoadCompletion) {

        let videoPath = pathForFileType(.noteVideo, fileName: name)

        Storage.storage().reference(withPath: videoPath).write(toFile: destination) { (url, error) in

            guard let url = url, error == nil else {
                completion(.failure(StorageError.unknown))
                return
            }

            completion(.success(url))
        }
    }

    /// Get download url for note image in Firebase Storage
    func downloadURL(forImage imageName: String, completion: @escaping ((Result<String, Error>) -> Void)) {

        let imagePath = pathForFileType(.noteImage, fileName: imageName)
        let imageReference = Storage.storage().reference(withPath: imagePath)

        imageReference.downloadURL { (url, error) in

            if let error = error {
                Logger.log(level: .error, "Could not get download url for image: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }

            guard let url = url else {
                Logger.log(level: .error, "Could not get url from Firebase storage download url call.")
                completion(.failure(StorageError.unknown))
                return
            }

            completion(.success(url.absoluteString))
        }
    }
}
