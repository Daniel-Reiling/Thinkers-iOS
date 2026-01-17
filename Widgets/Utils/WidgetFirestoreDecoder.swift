//
//  WidgetFirestoreDecoder.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseFirestore
import Foundation

struct WidgetFirestoreDecoder {

    static func recentNotes(from querySnapshot: QuerySnapshot?) -> [RecentNote]? {
        guard let snapshot = querySnapshot else { return nil }
        var recentNotes: [RecentNote] = []

        // Do stuff
        for document in snapshot.documents {
            let data = document.data()
            
            let nameOptional = data["name"] as? String
            let noteTypeOptional = data["note_type"] as? String

            // Parse the created date
            var createdOptional: Date?
            if let dateValue = data["date_created"] as? Timestamp {
                createdOptional = dateValue.dateValue()
            } else if let dict = data["date_created"] as? [String: Int64] {
                let seconds = dict["_seconds"] ?? 0
                let nanoseconds = dict["_nanoseconds"] ?? 0
                let timestamp = Timestamp(seconds: seconds, nanoseconds: Int32(nanoseconds))
                createdOptional = timestamp.dateValue()
            }

            guard let name = nameOptional, let noteType = noteTypeOptional, let createdDate = createdOptional else {
                continue
            }

            // Parse out thumbnail content based on note type
            var imageThumbnailName: String?
            var htmlText: String?

            switch noteType {
            case "NoteTypeThinkers":
                if let contentData = data["content"] as? [String: Any],
                   let scanArray = contentData["scans"] as? [[String: Any]],
                   let imageName = scanArray.first?["image"] as? String {
                    imageThumbnailName = imageName
                }
            case "NoteTypePhoto":
                if let contentData = data["content"] as? [String: Any],
                   let scanArray = contentData["photos"] as? [[String: Any]],
                   let imageName = scanArray.first?["image"] as? String {
                    imageThumbnailName = imageName
                }
            case "NoteTypeDocument":
                if let contentData = data["content"] as? [String: Any],
                   let scanArray = contentData["documents"] as? [[String: Any]],
                   let imageName = scanArray.first?["image"] as? String {
                    imageThumbnailName = imageName
                }
            case "NoteTypeWhiteboard":
                if let contentData = data["content"] as? [String: Any],
                   let scanArray = contentData["whiteboards"] as? [[String: Any]],
                   let imageName = scanArray.first?["image"] as? String {
                    imageThumbnailName = imageName
                }
            case "NoteTypeAudio":
                if let contentData = data["content"] as? [String: Any],
                   let audioContent = contentData["audio"] as? [String: Any],
                   let imageName = audioContent["thumbnail"] as? String {
                    imageThumbnailName = imageName
                }
            case "NoteTypeVideo":
                if let contentData = data["content"] as? [String: Any],
                   let videoContent = contentData["video"] as? [String: Any],
                   let imageName = videoContent["thumbnail"] as? String {
                    imageThumbnailName = imageName
                }
            case "NoteTypeText":
                if let contentData = data["content"] as? [String: Any],
                   let textData = contentData["text"] as? [String: Any],
                   let noteText = textData["html_text"] as? String {
                    htmlText = noteText
                }
            default: break
            }

            if imageThumbnailName == nil && htmlText == nil {
                continue
            }

            let newNote = RecentNote(documentID: document.documentID, name: name, thumbnailImageName: imageThumbnailName, htmlText: htmlText, noteType: noteType, created: createdDate)
            recentNotes.append(newNote)
        }

        return recentNotes
    }

    static func comments(from querySnapshot: QuerySnapshot?) -> [Comment]? {

        guard let snapshot = querySnapshot else { return nil }

        var comments: [Comment] = []
        for document in snapshot.documents {

            let data = document.data()

            let authorNameOptional = data["author_name"] as? String
            let authorUserID = data["author_user_id"] as? String
            let textOptional = data["text"] as? String
            let read = data["read_by_user"] as? Bool
            let noteIDOptional = data["note_id"] as? String

            var createdOptional: Date?
            if let dateValue = data["created"] as? Timestamp {
                createdOptional = dateValue.dateValue()
            } else if let dict = data["created"] as? [String: Int64] {
                let seconds = dict["_seconds"] ?? 0
                let nanoseconds = dict["_nanoseconds"] ?? 0
                let timestamp = Timestamp(seconds: seconds, nanoseconds: Int32(nanoseconds))
                createdOptional = timestamp.dateValue()
            }

            guard let authorName = authorNameOptional, let text = textOptional, let created = createdOptional, let noteID = noteIDOptional else {
                continue
            }

            let newComment = Comment(documentID: document.documentID, authorName: authorName, authorUserID: authorUserID, text: text, created: created, read: read ?? false, noteID: noteID)
            comments.append(newComment)
        }

        return comments
    }
}
