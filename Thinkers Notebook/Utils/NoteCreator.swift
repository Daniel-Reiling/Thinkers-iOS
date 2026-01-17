//
//  NoteCreator.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import Kingfisher
import AVKit
import FirebaseFirestore
import SwiftKeychainWrapper

struct NewNoteInformation {
    var title: String?
    var date: Date?
    var description: String?
    var searchableTexts: [String]?
    var tags: [String]?
    var systemTags: [String]?
    var isThinkersNotebook: Bool?
}

struct NoteCreator {

    // MARK: - Types
    enum Config {
        @UserDefault(GlobalConstants.UserDefaultKeys.thinkersCaptureType, defaultValue: nil)
        static var captureType: String?
    }

    enum NoteCreationError: Error {

        case videoConversionError
        case couldNotGenerateVideoThumbnail
        case couldNoteUploadImage
        case couldNotCreateNoteObject
        case couldNotGenerateAddress
        case couldNotGetFileNameForAudio
        case invalidFilePath
        case audioProcessing
        case unknown

        var localizedDescription: String {
            switch self {
            case .videoConversionError: return "Could not convert video to mp4 format."
            case .couldNotGenerateVideoThumbnail: return "Could not generate a video thumbnail from mp4 file."
            case .couldNoteUploadImage: return "An error occurred trying to upload an image."
            case .couldNotCreateNoteObject: return "There was an error trying to create new note object."
            case .couldNotGenerateAddress: return "Could not generate address from SwiftLocation response."
            case .couldNotGetFileNameForAudio: return "Could not get file name from uploading audio note."
            case .invalidFilePath: return "Could not generate url given file path."
            case .audioProcessing: return "Error in audio processing"
            case .unknown: return "Unknown error occurred during note creation attempt."
            }
        }
    }

    func newNoteFromTemp(_ tempNote: TemporaryOnboardingNote, parentFolder: ThinkersFolder, completion: @escaping (Result<ThinkersNote, Error>) -> Void) {
        switch tempNote.type {
        case .thinkersNote:
            guard let images = tempNote.images else {
                completion(.failure(NoteCreationError.unknown))
                return
            }
            newThinkersNote(fromImages: images, parentFolder: parentFolder, completion: completion)
        case .photoNote:
            guard let images = tempNote.images else {
                completion(.failure(NoteCreationError.unknown))
                return
            }
            newPhotoNote(fromImages: images, parentFolder: parentFolder, completion: completion)
        case .documentNote:
            guard let images = tempNote.images else {
                completion(.failure(NoteCreationError.unknown))
                return
            }
            newDocumentNote(fromImages: images, parentFolder: parentFolder, completion: completion)
        case .whiteboardNote:
            guard let images = tempNote.images else {
                completion(.failure(NoteCreationError.unknown))
                return
            }
            newWhiteboardNote(fromImages: images, parentFolder: parentFolder, completion: completion)
        case .audioNote:
            guard let url = tempNote.audioFileURL else {
                completion(.failure(NoteCreationError.unknown))
                return
            }
            newAudioNote(fromFileURL: url, parentFolder: parentFolder, completion: completion)
        case .videoNote:
            guard let url = URL(string: tempNote.videoFileURL ?? "") else {
                completion(.failure(NoteCreationError.unknown))
                return
            }
            newVideoNote(newVideoURL: url, parentFolder: parentFolder, completion: completion)
        default:
            Logger.log(level: .error, "Error here!!")
            completion(.failure(NoteCreationError.unknown))
        }
    }

    /// Creates new note from images of type THINKERS
    ///
    /// - Parameters:
    ///     - images: Array of images to use for new note
    ///
    /// - Returns: New note object
    func newThinkersNote(fromImages images: [UIImage],
                         parentFolder: ThinkersFolder?,
                         completion: @escaping (Result<ThinkersNote, Error>) -> Void) {
        
        // Check if machine learning is enabled
        let isMachineLearningEnabled = KeychainWrapper.standard.bool(forKey: GlobalConstants.Keychain.machineLearningEnabled) ?? true

        // Check if subscribed
        SubscriptionManager.isSubscribed { isSubscribed in

            ThinkersNoteProcessor().process(images: images, mlEnabled: isMachineLearningEnabled, isSubscribed: isSubscribed) { newNoteInfo in

                let isThinkersNotebook = newNoteInfo?.isThinkersNotebook ?? false

                // Determine if we should run handwriting detection on pages
                let shouldRunDetection = (isSubscribed || isThinkersNotebook) && isMachineLearningEnabled
  
                let noteReference = Server.update.getNewNoteReference()
                let imageNamesAfterUploading = self.uploadImagesAndGetNames(images,
                                                                       noteReference: noteReference,
                                                                       noteType: .thinkersNote,
                                                                       machineLearning: shouldRunDetection)

                #warning("OpenCV throwing errors and not processing images correctly")
//                let colorCorrectedImages = images.map({ OpenCVWrapper.processImage(forOptionColor: $0) })
                let colorCorrectedImages = images
                let correctedImageNamesAfterUploading = self.uploadImagesAndGetNames(colorCorrectedImages,
                                                                                noteReference: noteReference,
                                                                                noteType: .thinkersNote,
                                                                                machineLearning: false)
                
                print(imageNamesAfterUploading)
                print(correctedImageNamesAfterUploading)
                
                guard imageNamesAfterUploading.count == correctedImageNamesAfterUploading.count else {
                    completion(.failure(NoteCreationError.unknown))
                    return
                }

                var scans: [ThinkersScan] = []
                for index in 0..<imageNamesAfterUploading.count {
                    scans.append(ThinkersScan(image: correctedImageNamesAfterUploading[index],
                                              original: imageNamesAfterUploading[index],
                                              transcriptionText: nil))
                }

                let content = ThinkersNoteContent(scans: scans)

                self.newNoteWith(content, forNoteType: .thinkersNote, parentFolder: parentFolder, documentReference: noteReference, noteInfo: newNoteInfo, completion: completion)
            }
        }
    }

    /// Creates new note from images of type Photo
    ///
    /// - Parameters:
    ///     - images: Array of images to use for new note
    ///
    /// - Returns: New note object
    func newPhotoNote(fromImages images: [UIImage], parentFolder: ThinkersFolder?, completion: @escaping (Result<ThinkersNote, Error>) -> Void) {
        let noteReference = Server.update.getNewNoteReference()
        let imageNamesAfterUploading = uploadImagesAndGetNames(images,
                                                               noteReference: noteReference,
                                                               noteType: .photoNote,
                                                               machineLearning: nil)

        // Run image labeling on images
        let group = DispatchGroup()
        var imageLabels: [String] = []
        for index in 0..<images.count {
            group.enter()
            ImageLabelDetector.label(images[index]) { (result) in
                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Failed to label image due to error: \(error.localizedDescription)")
                case .success(let labels):
                    imageLabels.append(contentsOf: labels)
                }
                group.leave()
            }
        }

        group.notify(queue: DispatchQueue.global(qos: .userInitiated)) {
            let noteInfo = NewNoteInformation(systemTags: imageLabels)
            let photos = imageNamesAfterUploading.map({ ThinkersPhoto(image: $0, original: $0) })
            let content = PhotoNoteContent(photos: photos)
            self.newNoteWith(content, forNoteType: .photoNote, parentFolder: parentFolder, documentReference: noteReference, noteInfo: noteInfo, completion: completion)
        }
    }

    /// Creates new note from images of type Document
    ///
    /// - Parameters:
    ///     - images: Array of images to use for new note
    ///
    /// - Returns: New note object
    func newDocumentNote(fromImages images: [UIImage], parentFolder: ThinkersFolder?, completion: @escaping (Result<ThinkersNote, Error>) -> Void) {

        let noteReference = Server.update.getNewNoteReference()
        let imageNamesAfterUploading = uploadImagesAndGetNames(images,
                                                               noteReference: noteReference,
                                                               noteType: .documentNote,
                                                               machineLearning: nil)

        let runDetection = KeychainWrapper.standard.bool(forKey: GlobalConstants.Keychain.machineLearningEnabled) ?? true

        if runDetection {
            // Run text detection on images
            let group = DispatchGroup()
            let textDetections = AtomicDict<Int, String>()
            for index in 0..<images.count {
                let image = images[index]

                group.enter()
                DocumentTextDetector.detectText(image) { (result) in
                    switch result {
                    case .failure(let error):
                        Logger.log(level: .warn, "Could not preform text detection on document with error: \(error.localizedDescription)")
                    case .success(let text):
                        textDetections[index] = text
                    }

                    group.leave()
                }
            }

            group.notify(queue: DispatchQueue.global(qos: .userInitiated)) {
                var documents: [ThinkersDocument] = []
                for index in 0..<imageNamesAfterUploading.count {
                    let imageName = imageNamesAfterUploading[index]
                    documents.append(ThinkersDocument(image: imageName, original: imageName, transcriptionText: textDetections[index]))
                }
                let content = DocumentNoteContent(documents: documents)
                self.newNoteWith(content, forNoteType: .documentNote, parentFolder: parentFolder, documentReference: noteReference, completion: completion)
            }
        } else {
            let documents = imageNamesAfterUploading.map({ ThinkersDocument(image: $0, original: $0, transcriptionText: nil) })
            let content = DocumentNoteContent(documents: documents)
            self.newNoteWith(content, forNoteType: .documentNote, parentFolder: parentFolder, documentReference: noteReference, completion: completion)
        }
    }

    /// Creates new note from images of type Whiteboard
    ///
    /// - Parameters:
    ///     - images: Array of images to use for new note
    ///
    /// - Returns: New note object
    func newWhiteboardNote(fromImages images: [UIImage], parentFolder: ThinkersFolder?, completion: @escaping (Result<ThinkersNote, Error>) -> Void) {
        let noteReference = Server.update.getNewNoteReference()
        let imageNamesAfterUploading = uploadImagesAndGetNames(images,
                                                               noteReference: noteReference,
                                                               noteType: .whiteboardNote,
                                                               machineLearning: nil)

        let whiteboards = imageNamesAfterUploading.map({ ThinkersWhiteboard(image: $0, original: $0) })
        let content = WhiteboardNoteContent(whiteboards: whiteboards)
        newNoteWith(content, forNoteType: .whiteboardNote, parentFolder: parentFolder, documentReference: noteReference, completion: completion)
    }

    /// Creates new note with video of type Video
    ///
    /// - Parameters:
    ///     - videoFilePath: local file path for the video
    ///
    /// - Returns: New note object
    func newVideoNote(newVideoURL: URL, parentFolder: ThinkersFolder?, completion: @escaping (Result<ThinkersNote, Error>) -> Void) {

        // Get new reference for note
        let noteReference = Server.update.getNewNoteReference()

        // Create name for new converted MP4 video file
        let newVideoFileName = "\(UUID().uuidString).mp4"

        // Convert .mov video file to .mp4
        VideoTools.convertVideo(at: newVideoURL, toFile: newVideoFileName) { (outputURL, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let outputURL = outputURL else {
                completion(.failure(NoteCreationError.videoConversionError))
                return
            }

            let shouldRunMachinelearning = KeychainWrapper.standard.bool(forKey: GlobalConstants.Keychain.machineLearningEnabled) ?? true

            // Create metadata for video file
            let metadata = FileMetadata(noteType: .videoNote,
                                        noteID: noteReference.documentID,
                                        index: nil,
                                        createdDate: Date(),
                                        runMachineLearning: shouldRunMachinelearning)

            // Upload Video
            Server.storage.uploadVideoClip(outputURL,
                                           withName: newVideoFileName,
                                           metadata: metadata,
                                           completion: nil)

            // Video is now converted over to MP4 and saved at correct file path

            // Generate the thumbnail
            AVAsset(url: outputURL).generateThumbnail { (image) in

                guard let thumbnailImage = image else {
                    completion(.failure(NoteCreationError.couldNotGenerateVideoThumbnail))
                    return
                }

                // Name thumbnail image and upload
                guard let thumbnailName = ImageTools.uploadAndCacheNewImage(thumbnailImage, fileMetadata: nil) else {
                    completion(.failure(NoteCreationError.couldNoteUploadImage))
                    return
                }

                // Create new note object
                let thinkersVideo = ThinkersVideo(video: newVideoFileName, thumbnail: thumbnailName, transcriptionText: nil)
                let newContent = VideoNoteContent(video: thinkersVideo)

                self.newNoteWith(newContent,
                                 forNoteType: .videoNote,
                                 parentFolder: parentFolder,
                                 documentReference: noteReference,
                                 completion: completion)
            }

        }
    }
    
    /// Creates new note with video of type Video
    ///
    /// - Parameters:
    ///     - audioFilePath: local file path for the video
    ///
    /// - Returns: New note object
    func newAudioNote(fromFileURL audioFilePath: String, parentFolder: ThinkersFolder?, completion: @escaping (Result<ThinkersNote, Error>) -> Void) {

        let noteReference = Server.update.getNewNoteReference()

        // Create URL from url string provided
        guard let audioFileURL = URL(string: audioFilePath) else {
            completion(.failure(NoteCreationError.invalidFilePath))
            return
        }

        // Give the new audio clip a name
        let audioFileName = "\(UUID().uuidString).m4a"

        // Generate a permanent local url for the file
        guard let permanentAduioFileURL = FileManager.audioDirectory?.appendingPathComponent(audioFileName) else {
            completion(.failure(NoteCreationError.invalidFilePath))
            return
        }

        // Copy the tmp file to the permanent file location
        do {
            try FileManager.default.copyItem(at: audioFileURL, to: permanentAduioFileURL)
        } catch {
            completion(.failure(NoteCreationError.invalidFilePath))
            return
        }

        // Generate photo for audio file
        AudioVisualizationView.imageWith(url: permanentAduioFileURL) { (thumb) in

            var thumbnailName: String?
            if let image = thumb, let name = ImageTools.uploadAndCacheNewImage(image, fileMetadata: nil) {
                thumbnailName = name
            }

            let shouldRunMachinelearning = KeychainWrapper.standard.bool(forKey: GlobalConstants.Keychain.machineLearningEnabled) ?? true

            // Create metadata for audio file
            let metadata = FileMetadata(noteType: .audioNote,
                                        noteID: noteReference.documentID,
                                        index: nil,
                                        createdDate: Date(),
                                        runMachineLearning: shouldRunMachinelearning)

            // Upload file to Firebase Storage and get generated file name
            Server.storage.uploadAudioClip(audioFileURL,
                                           audioClipName: audioFileName,
                                           metadata: metadata,
                                           completion: nil)

            // Create data model instance for note
            let thinkersAudio = ThinkersAudio(audio: audioFileName, thumbnail: thumbnailName)
            let content = AudioNoteContent(audio: thinkersAudio)

            self.newNoteWith(content, forNoteType: .audioNote, parentFolder: parentFolder, documentReference: noteReference, completion: completion)
        }
    }

    /// Creates new note of type Text
    ///
    /// - Returns: New note object
    func newTextNote(parentFolder: ThinkersFolder?, completion: @escaping (Result<ThinkersNote, Error>) -> Void) {
        let noteReference = Server.update.getNewNoteReference()
        let content = TextNoteContent(text: ThinkersText(htmlText: ""))
        newNoteWith(content, forNoteType: .textNote, parentFolder: parentFolder, documentReference: noteReference, completion: completion)
    }

    // MARK: - Private Methods
    private func newNoteWith(_ content: NoteContent,
                             forNoteType noteType: NoteType,
                             parentFolder: ThinkersFolder?,
                             documentReference: DocumentReference,
                             noteInfo: NewNoteInformation? = nil,
                             completion: @escaping (Result<ThinkersNote, Error>) -> Void) {

        // Create new
        let dateNow = Date()
        let noteTitle = noteInfo?.title ?? titleForNote(noteType, date: dateNow)
        let noteDescription = noteInfo?.description ?? descriptionForNote(noteType, date: dateNow)

        LocationTracker.shared.getThinkersLocation { (result) in

            let location: ThinkersLocation?
            switch result {
            case .failure:
                Logger.log(level: .info, "Could not get location for new note.")
                location = nil
            case .success(let foundLocation):
                location = foundLocation
            }

            // Now we either have the location or we don't

            let note = ThinkersNote(documentID: documentReference.documentID,
                                    folderID: parentFolder?.documentID,
                                    userID: UserManager.userID,
                                    name: noteTitle,
                                    description: noteDescription,
                                    noteType: noteType,
                                    created: dateNow,
                                    lastAccessed: dateNow,
                                    lastModified: dateNow,
                                    isShared: parentFolder?.isShared ?? false,
                                    tags: noteInfo?.tags ?? [],
                                    systemTags: noteInfo?.systemTags ?? [],
                                    location: location,
                                    content: content)

            // Upload note to database
            
            Logger.log(level: .debug, "DEBUG STEP 5")

            // Check if the user has internet
            if NetworkMonitor.shared.isConnected {
                Server.update.addNote(note, usingReference: documentReference, completion: completion)
            } else {
                Server.update.addNote(note, usingReference: documentReference, completion: nil)
                completion(.success(note))
            }
        }
    }

    private func titleForNote(_ noteType: NoteType, date: Date) -> String {
        return "\(noteType.title()) Note from \(date.monthDayDisplay) at \(date.timeDisplay)"
    }

    private func descriptionForNote(_ noteType: NoteType, date: Date) -> String {

        var noteDescription = "\(noteType.title()) Note captured on \(date.monthDayDisplay) at \(date.timeDisplay)"

        // Add location if possible

        // Add user name if possible
        if let name = UserManager.firebaseName {
            noteDescription.append(" by \(name)")
        }
        return noteDescription
    }

    private func uploadImagesAndGetNames(_ images: [UIImage],
                                         noteReference: DocumentReference,
                                         noteType: NoteType,
                                         machineLearning: Bool?) -> [String] {

        let shouldRunMachineLearning = machineLearning == false ? false : KeychainWrapper.standard.bool(forKey: GlobalConstants.Keychain.machineLearningEnabled) ?? true

        let uploadDate = Date()
    

        var names: [String] = []
        for index in 0..<images.count {
            let image = images[index]

            let metadata = FileMetadata(noteType: noteType,
                                        noteID: noteReference.documentID,
                                        index: index,
                                        createdDate: uploadDate,
                                        runMachineLearning: shouldRunMachineLearning)
            
            print("DEBUG 1")

            guard let imageName = ImageTools.uploadAndCacheNewImage(image, fileMetadata: metadata) else { continue }
            print("DEBUG 2")
            names.append(imageName)
        }

        return names
    }
}

 extension String {

    func removingAllWhitespaces() -> String {
        return removingCharacters(from: .whitespaces)
    }

    func removingCharacters(from set: CharacterSet) -> String {
        var newString = self
        newString.removeAll { char -> Bool in
            guard let scalar = char.unicodeScalars.first else { return false }
            return set.contains(scalar)
        }
        return newString
    }
}
