//
//  ThinkersNote.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersNote: FolderDisplayable, FirebaseModel {

    let schemaVersion = 2

    // MARK: - Shared Note Properties
    var documentID: String
    var folderID: String?
    var userID: String
    var name: String
    var description: String?
    var noteType: NoteType
    var created: Date
    var lastAccessed: Date
    var lastModified: Date
    var isShared: Bool
    var shortLink: String?
    var tags: [String]
    var systemTags: [String]
    var location: ThinkersLocation?

    // MARK: - Note Type Specific
    var content: NoteContent

    // MARK: - Public Methods
    var shareableURL: URL? {
        if let shortLink = shortLink, let url = URL(string: shortLink) {
            return url
        } else if let url = ThinkersURL.sharableNoteURL(noteID: documentID) {
            return url
        } else {
            return nil
        }
    }

    var imageThumbnailPath: String? {
        switch noteType {
        case .thinkersNote: return (content as? ThinkersNoteContent)?.scans.first?.image
        case .photoNote: return (content as? PhotoNoteContent)?.photos.first?.image
        case .documentNote: return (content as? DocumentNoteContent)?.documents.first?.image
        case .whiteboardNote: return (content as? WhiteboardNoteContent)?.whiteboards.first?.image
        case .videoNote: return (content as? VideoNoteContent)?.video.thumbnail
        case .audioNote: return (content as? AudioNoteContent)?.audio.thumbnail
        default: return nil
        }
    }

    var containsTranscription: Bool {
        switch noteType {
        case .thinkersNote:
            if let scans = (content as? ThinkersNoteContent)?.scans {
                for scan in scans where scan.transcriptionText != nil {
                    return true
                }
            }
        case .photoNote:
            return false
        case .documentNote:
            if let documents = (content as? DocumentNoteContent)?.documents {
                for document in documents where document.transcriptionText != nil {
                    return true
                }
            }
        case .whiteboardNote:
            return false
        case .textNote:
            return false
        case .audioNote:
            if (content as? AudioNoteContent)?.audio.transcriptionText != nil {
                return true
            }
        case .videoNote:
            if (content as? VideoNoteContent)?.video.transcriptionText != nil {
                return true
            }
        }

        return false
    }

    var thinkersTranscriptions: [Int: String]? {
        var transcriptions: [Int: String] = [:]
        if let scans = (content as? ThinkersNoteContent)?.scans {
            for index in 0..<scans.count {
                if let transcription = scans[index].transcriptionText {
                    transcriptions[index + 1] = transcription
                }
            }
        }

        return transcriptions.isEmpty ? nil : transcriptions
    }

    var documentTranscriptions: [Int: String]? {
        var transcriptions: [Int: String] = [:]
        if let documents = (content as? DocumentNoteContent)?.documents {
            for index in 0..<documents.count {
                if let transcription = documents[index].transcriptionText {
                    transcriptions[index + 1] = transcription
                }
            }
        }

        return transcriptions.isEmpty ? nil : transcriptions
    }

    var whiteboardTranscriptions: [Int: String]? {
        var transcriptions: [Int: String] = [:]
        if let whiteboards = (content as? WhiteboardNoteContent)?.whiteboards {
            for index in 0..<whiteboards.count {
                if let transcription = whiteboards[index].transcriptionText {
                    transcriptions[index + 1] = transcription
                }
            }
        }

        return transcriptions.isEmpty ? nil : transcriptions
    }

    var audioTranscription: String? {
        return (content as? AudioNoteContent)?.audio.transcriptionText
    }

    var videoTranscription: String? {
        return (content as? VideoNoteContent)?.video.transcriptionText
    }

    /// Returns array of tuples representing (image, original)
    func imagePaths() -> [(String, String?)]? {
        switch noteType {
        case .thinkersNote: return (content as? ThinkersNoteContent)?.scans.compactMap({ ($0.image, $0.original) })
        case .photoNote: return (content as? PhotoNoteContent)?.photos.compactMap({ ($0.image, $0.original) })
        case .documentNote: return (content as? DocumentNoteContent)?.documents.compactMap({ ($0.image, $0.original) })
        case .whiteboardNote: return (content as? WhiteboardNoteContent)?.whiteboards.compactMap({ ($0.image, $0.original) })
        default: return nil
        }
    }

    func imageNames() -> [String]? {
        switch noteType {
        case .thinkersNote: return (content as? ThinkersNoteContent)?.scans.compactMap({ $0.image })
        case .photoNote: return (content as? PhotoNoteContent)?.photos.compactMap({ $0.image })
        case .documentNote: return (content as? DocumentNoteContent)?.documents.compactMap({ $0.image })
        case .whiteboardNote: return (content as? WhiteboardNoteContent)?.whiteboards.compactMap({ $0.image })
        default: return nil
        }
    }

    func htmlText() -> String? {
        return (content as? TextNoteContent)?.text.htmlText
    }

    /// Updates image specified, uploads to FB Storage and updates data model
    mutating func updateImage(atIndex index: Int, toImage image: UIImage) -> ThinkersNote? {

        // Create meta data for new image
        let metaData = FileMetadata(noteType: noteType,
                                    noteID: documentID,
                                    index: index,
                                    createdDate: Date(),
                                    runMachineLearning: false)

        guard let newImageName = ImageTools.uploadAndCacheNewImage(image, fileMetadata: metaData) else { return nil }

        let oldImageName = imagePaths()?[index].0

        switch noteType {
        case .thinkersNote:
            guard var thinkersContent = content as? ThinkersNoteContent else { return nil }
            thinkersContent.scans[index].image = newImageName
            self.content = thinkersContent
            Server.update.updateNote(self)
        case .photoNote:
            guard var photoContent = content as? PhotoNoteContent else { return nil }
            photoContent.photos[index].image = newImageName
            self.content = photoContent
        case .documentNote:
            guard var documentContent = content as? DocumentNoteContent else { return nil }
            documentContent.documents[index].image = newImageName
            self.content = documentContent
        case .whiteboardNote:
            guard var whiteboardContent = content as? WhiteboardNoteContent else { return nil }
            whiteboardContent.whiteboards[index].image = newImageName
            self.content = whiteboardContent
        default: return nil
        }

        Server.update.updateNote(self)

        // If previous image was not the same as original, go delete that image
        if let oldName = oldImageName, oldName != imagePaths()?[index].1 {
            ImageTools.removeImageWithName(oldName)
        }

        return self
    }

    mutating func deleteImage(atIndex index: Int) -> ThinkersNote? {
        switch noteType {
        case .thinkersNote:
            guard var thinkersContent = content as? ThinkersNoteContent else { return nil }
            thinkersContent.scans.remove(at: index)
            self.content = thinkersContent
            Server.update.updateNote(self)
        case .photoNote:
            guard var photoContent = content as? PhotoNoteContent else { return nil }
            photoContent.photos.remove(at: index)
            self.content = photoContent
        case .documentNote:
            guard var documentContent = content as? DocumentNoteContent else { return nil }
            documentContent.documents.remove(at: index)
            self.content = documentContent
        case .whiteboardNote:
            guard var whiteboardContent = content as? WhiteboardNoteContent else { return nil }
            whiteboardContent.whiteboards.remove(at: index)
            self.content = whiteboardContent
        default: return nil
        }

        Server.update.updateNote(self)
        return self
    }
}

// MARK: - Decoding
extension ThinkersNote {

    static func decode(fromDict dict: [String: Any], documentID: String) -> ThinkersNote? {

        // If schemaVersion does not exist attempt to decode for first schema version
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else {
            return decodeSchemaVersion1(dict, documentID)
        }

        // Decode note based on which schema version is present
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict, documentID)
        case 2: return decodeSchemaVersion2(dict, documentID)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any], _ documentID: String) -> ThinkersNote? {
        do {
            let noteID = documentID
            let folderID = try dict.string(FirebaseKeys.Note.folderID)
            let userID = try dict.string(FirebaseKeys.Note.userID)
            let name = try dict.string(FirebaseKeys.Note.name)
            let description = try dict.stringOptional(FirebaseKeys.Note.description)
            let noteType = try dict.noteType(FirebaseKeys.Note.noteType)
            let created = try dict.date(FirebaseKeys.Note.created)
            let lastAccessed = try dict.date(FirebaseKeys.Note.lastAccessed)
            let lastModified = try dict.date(FirebaseKeys.Note.lastModified)
            let isShared = try dict.bool(FirebaseKeys.Note.isShared)
            let shortLink = try dict.stringOptional(FirebaseKeys.Note.shortLink)
            let tags = try dict.stringArray(FirebaseKeys.Note.tags)
            let systemTags = try dict.stringArray(FirebaseKeys.Note.systemTags)
            let location: ThinkersLocation? = nil

            let scans = try dict.dictArray(FirebaseKeys.Note.scans).compactMap({ ThinkersScan.decode(fromDict: $0) })
            let content = ThinkersNoteContent(scans: scans)

            return ThinkersNote(documentID: noteID,
                                folderID: (folderID == "") ? nil : folderID,
                                userID: userID,
                                name: name,
                                description: description,
                                noteType: noteType,
                                created: created,
                                lastAccessed: lastAccessed,
                                lastModified: lastModified,
                                isShared: isShared,
                                shortLink: shortLink,
                                tags: tags,
                                systemTags: systemTags,
                                location: location,
                                content: content)
        } catch { return nil }
    }

    private static func decodeSchemaVersion2(_ dict: [String: Any], _ documentID: String) -> ThinkersNote? {
        do {
            let noteID = documentID
            let folderID = try dict.stringOptional(FirebaseKeys.Note.folderID)
            let userID = try dict.string(FirebaseKeys.Note.userID)
            let name = try dict.string(FirebaseKeys.Note.name)
            let description = try dict.stringOptional(FirebaseKeys.Note.description)
            let noteType = try dict.noteType(FirebaseKeys.Note.noteType)
            let created = try dict.date(FirebaseKeys.Note.created)
            let lastAccessed = try dict.date(FirebaseKeys.Note.lastAccessed)
            let lastModified = try dict.date(FirebaseKeys.Note.lastModified)
            let isShared = try dict.bool(FirebaseKeys.Note.isShared)
            let shortLink = try dict.stringOptional(FirebaseKeys.Note.shortLink)
            let tags = try dict.stringArray(FirebaseKeys.Note.tags)
            let systemTags = try dict.stringArray(FirebaseKeys.Note.systemTags)

            var location: ThinkersLocation?
            if let locationSubDict = try dict.subDictOptional(FirebaseKeys.Note.location) {
                location = ThinkersLocation.decode(fromDict: locationSubDict)
            }

            guard let content = decodedContent(noteType, try dict.subDict(FirebaseKeys.Note.content)) else { return nil }

            return ThinkersNote(documentID: noteID,
                                folderID: (folderID == "") ? nil : folderID,
                                userID: userID,
                                name: name,
                                description: description,
                                noteType: noteType,
                                created: created,
                                lastAccessed: lastAccessed,
                                lastModified: lastModified,
                                isShared: isShared,
                                shortLink: shortLink,
                                tags: tags,
                                systemTags: systemTags,
                                location: location,
                                content: content)
        } catch { return nil }
    }

    private static func decodedContent(_ noteType: NoteType, _ dict: [String: Any]) -> NoteContent? {
        switch noteType {
        case .thinkersNote: return ThinkersNoteContent.decode(fromDict: dict)
        case .photoNote: return PhotoNoteContent.decode(fromDict: dict)
        case .documentNote: return DocumentNoteContent.decode(fromDict: dict)
        case .whiteboardNote: return WhiteboardNoteContent.decode(fromDict: dict)
        case .videoNote: return VideoNoteContent.decode(fromDict: dict)
        case .audioNote: return AudioNoteContent.decode(fromDict: dict)
        case .textNote: return TextNoteContent.decode(fromDict: dict)
        }
    }
}

// MARK: - Encoding
extension ThinkersNote {

    func encode() -> [String: Any]? {
        guard let encodedContent = encodedNoteContent() else { return nil }
        return [
            FirebaseKeys.schemaVersion: schemaVersion,
            FirebaseKeys.Note.folderID: folderID as Any,
            FirebaseKeys.Note.userID: userID,
            FirebaseKeys.Note.name: name,
            FirebaseKeys.Note.description: description as Any,
            FirebaseKeys.Note.noteType: noteType.rawValue,
            FirebaseKeys.Note.created: created,
            FirebaseKeys.Note.lastAccessed: lastAccessed,
            FirebaseKeys.Note.lastModified: lastModified,
            FirebaseKeys.Note.isShared: isShared,
            FirebaseKeys.Note.shortLink: shortLink as Any,
            FirebaseKeys.Note.tags: tags,
            FirebaseKeys.Note.systemTags: systemTags,
            FirebaseKeys.Note.location: location?.encode() as Any,
            FirebaseKeys.Note.content: encodedContent
        ]
    }

    func encodedNoteContent() -> [String: Any]? {
        switch noteType {
        case .thinkersNote: return (content as? ThinkersNoteContent)?.encode()
        case .photoNote: return (content as? PhotoNoteContent)?.encode()
        case .documentNote: return (content as? DocumentNoteContent)?.encode()
        case .whiteboardNote: return (content as? WhiteboardNoteContent)?.encode()
        case .videoNote: return (content as? VideoNoteContent)?.encode()
        case .audioNote: return (content as? AudioNoteContent)?.encode()
        case .textNote: return (content as? TextNoteContent)?.encode()
        }
    }
}
