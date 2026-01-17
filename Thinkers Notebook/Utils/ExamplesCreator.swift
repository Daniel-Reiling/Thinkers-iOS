//
//  ExamplesCreator.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class ExamplesCreator {

    struct Constants {

        struct THINKERS {
            static let title = "Deep Work: THINKERS Workshop Book Club"
            static let description = "My ideas for the book club on thinkers-workshop.com"
            static let tags = ["Example 📝"]
        }

        struct Photo {
            static let title = "Inspiration"
            static let description = "\"I have not failed. I’ve just found 10,000 ways that won’t work.\""
            static let tags = ["Example 📝"]
        }

        struct Whiteboard {
            static let title = "Marketing Meeting Notes"
            static let description = "Understanding the customer's journey through the sales and marketing process."
            static let tags = ["Example 📝"]
        }

        struct Document {
            static let title = "The Road Not Taken"
            static let description = "My favorite poem by Robert Frost."
            static let tags = ["Example 📝"]
        }

        struct Audio {
            static let title = "Voice notes are convenient"
            static let description = "Whenever inspiration strikes, voice your ideas using the app."
            static let tags = ["Example 📝"]
        }

        struct Video {
            static let title = "Thank you for trying the app"
            static let description = "We appreciate you taking the time to try out the app."
            static let tags = ["Example 📝"]
        }

        static let systemTags = ["Example-Note"]
    }

    func createExamples(forUserID userID: String, completion: @escaping ((Bool) -> Void)) {

        // Create example folder
        let folder = ThinkersFolder(documentID: "",
                                    parentID: nil,
                                    userID: userID,
                                    name: "Examples",
                                    description: "This is an example of the types of ideas you can capture using the app.",
                                    itemCount: nil,
                                    created: Date(),
                                    lastAccessed: Date(),
                                    backgroundColor: nil,
                                    backgroundImageURL: "https://firebasestorage.googleapis.com/v0/b/thinkersnotebook.appspot.com/o/example-folder-content%2Fexample_folder_background.jpg?alt=media&token=c6efe04b-2c45-480d-aab9-e25acdf45d0f",
                                    isShared: false,
                                    shortLink: nil)

        // Ensure the folder was created for user
        guard let folderID = Server.update.addFolder(folder) else {
            completion(false)
            return
        }

        // Load example data from local storage
        let thinkersImage = UIImage(named: "example_thinkers")!
        let photoImage = UIImage(named: "example_photo")!
        let whiteboardImage = UIImage(named: "example_whiteboard")!
        let documentImage = UIImage(named: "example_document")!

        let audioURL = Bundle.main.url(forResource: "example_audio", withExtension: "m4a")!
        let videoURL = Bundle.main.url(forResource: "example_video", withExtension: "mp4")!

        let audioThumbnail = UIImage(named: "audio_thumb")!
        let videoThumbnail = UIImage(named: "video_thumb")!

        // Copy audio and video to local storage and upload
        let audioFileName = "\(UUID().uuidString).m4a"
        let finalAudioURL = FileManager.audioDirectory!.appendingPathComponent(audioFileName)

        let videoFileName = "\(UUID().uuidString).mp4"
        let finalVideoURL = FileManager.videoDirectory!.appendingPathComponent(videoFileName)

        do {
            try FileManager.default.copyItem(atPath: audioURL.path, toPath: finalAudioURL.path)
            try FileManager.default.copyItem(atPath: videoURL.path, toPath: finalVideoURL.path)
        } catch {
            completion(false)
            return
        }

        // Upload examples to user-content
        let thinkersImageName = ImageTools.uploadAndCacheNewImage(thinkersImage, fileMetadata: nil)!
        let photoImageName = ImageTools.uploadAndCacheNewImage(photoImage, fileMetadata: nil)!
        let whiteboardImageName = ImageTools.uploadAndCacheNewImage(whiteboardImage, fileMetadata: nil)!
        let documentImageName = ImageTools.uploadAndCacheNewImage(documentImage, fileMetadata: nil)!

        Server.storage.uploadAudioClip(finalAudioURL, audioClipName: audioFileName, metadata: nil, completion: nil)
        Server.storage.uploadVideoClip(finalVideoURL, withName: videoFileName, metadata: nil, completion: nil)

        let audioThumbName = ImageTools.uploadAndCacheNewImage(audioThumbnail, fileMetadata: nil)!
        let videoThumbName = ImageTools.uploadAndCacheNewImage(videoThumbnail, fileMetadata: nil)!

        // Create THINKERS Note
        let scan = ThinkersScan(image: thinkersImageName, original: thinkersImageName, transcriptionText: nil)
        let thinkersContent = ThinkersNoteContent(scans: [scan])
        let thinkersNote = ThinkersNote(documentID: "",
                                        folderID: folderID,
                                        userID: userID,
                                        name: Constants.THINKERS.title,
                                        description: Constants.THINKERS.description,
                                        noteType: .thinkersNote,
                                        created: Date(),
                                        lastAccessed: Date(),
                                        lastModified: Date(),
                                        isShared: false,
                                        shortLink: nil,
                                        tags: Constants.THINKERS.tags,
                                        systemTags: Constants.systemTags,
                                        location: nil,
                                        content: thinkersContent)

        Server.update.addNote(thinkersNote, completion: nil)

        // Create Photo Note
        let photo = ThinkersPhoto(image: photoImageName, original: photoImageName)
        let photoContent = PhotoNoteContent(photos: [photo])
        let photoNote = ThinkersNote(documentID: "",
                                     folderID: folderID,
                                     userID: userID,
                                     name: Constants.Photo.title,
                                     description: Constants.Photo.description,
                                     noteType: .photoNote,
                                     created: Date(),
                                     lastAccessed: Date(),
                                     lastModified: Date(),
                                     isShared: false,
                                     shortLink: nil,
                                     tags: Constants.Photo.tags,
                                     systemTags: Constants.systemTags,
                                     location: nil,
                                     content: photoContent)

        Server.update.addNote(photoNote, completion: nil)

        // Create Whitebaord Note
        let whiteboard = ThinkersWhiteboard(image: whiteboardImageName, original: whiteboardImageName, transcriptionText: nil)
        let whiteboardContent = WhiteboardNoteContent(whiteboards: [whiteboard])
        let whiteboardNote = ThinkersNote(documentID: "",
                                          folderID: folderID,
                                          userID: userID,
                                          name: Constants.Whiteboard.title,
                                          description: Constants.Whiteboard.description,
                                          noteType: .whiteboardNote,
                                          created: Date(),
                                          lastAccessed: Date(),
                                          lastModified: Date(),
                                          isShared: false,
                                          shortLink: nil,
                                          tags: Constants.Whiteboard.tags,
                                          systemTags: Constants.systemTags,
                                          location: nil,
                                          content: whiteboardContent)

        Server.update.addNote(whiteboardNote, completion: nil)

        // Create Document Note
        let document = ThinkersDocument(image: documentImageName, original: documentImageName, transcriptionText: nil)
        let documentContent = DocumentNoteContent(documents: [document])
        let documentNote = ThinkersNote(documentID: "",
                                        folderID: folderID,
                                        userID: userID,
                                        name: Constants.Document.title,
                                        description: Constants.Document.description,
                                        noteType: .documentNote,
                                        created: Date(),
                                        lastAccessed: Date(),
                                        lastModified: Date(),
                                        isShared: false,
                                        shortLink: nil,
                                        tags: Constants.Document.tags,
                                        systemTags: Constants.systemTags,
                                        location: nil,
                                        content: documentContent)

        Server.update.addNote(documentNote, completion: nil)

        // Create Audio Note
        let audio = ThinkersAudio(audio: audioFileName, thumbnail: audioThumbName, transcriptionText: nil)
        let audioContent = AudioNoteContent(audio: audio)
        let audioNote = ThinkersNote(documentID: "",
                                     folderID: folderID,
                                     userID: userID,
                                     name: Constants.Audio.title,
                                     description: Constants.Audio.description,
                                     noteType: .audioNote,
                                     created: Date(),
                                     lastAccessed: Date(),
                                     lastModified: Date(),
                                     isShared: false,
                                     shortLink: nil,
                                     tags: Constants.Audio.tags,
                                     systemTags: Constants.systemTags,
                                     location: nil,
                                     content: audioContent)

        Server.update.addNote(audioNote, completion: nil)

        // Create Video Note
        let video = ThinkersVideo(video: videoFileName, thumbnail: videoThumbName, transcriptionText: nil)
        let videoContent = VideoNoteContent(video: video)
        let videoNote = ThinkersNote(documentID: "",
                                     folderID: folderID,
                                     userID: userID,
                                     name: Constants.Video.title,
                                     description: Constants.Video.description,
                                     noteType: .videoNote,
                                     created: Date(),
                                     lastAccessed: Date(),
                                     lastModified: Date(),
                                     isShared: false,
                                     shortLink: nil,
                                     tags: Constants.Video.tags,
                                     systemTags: Constants.systemTags,
                                     location: nil,
                                     content: videoContent)

        Server.update.addNote(videoNote, completion: nil)

        // FINISHED!!!
        completion(true)
    }
}
