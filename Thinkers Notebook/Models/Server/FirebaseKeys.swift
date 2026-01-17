//
//  FirebaseKeys.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

/// Struct containing all keys for firebase collections and documents
struct FirebaseKeys {

    // Common keys
    static let schemaVersion = "schema_version"

    /// Firebstore collection names
    struct Collections {
        static let users = "Users"
        static let folders = "Folders"
        static let notes = "Notes"
        static let announcements = "Announcements"
        static let comments = "Comments"
        static let appGuide = "AppGuide"
    }

    /// User document keys
    struct User {
        static let userID = "user_id"
        static let name = "name"
        static let email = "email"
        static let imageURL = "image"
        static let tags = "tags"
        static let pushNotificationToken = "pushNotificationToken"
        static let accountType = "account_type"
        static let nextRenewalDate = "next_renewal_date"
        static let renewalFrequency = "renewal_frequency"
        static let platform = "platform"
    }

    /// Folder document keys
    struct Folder {
        static let documentID = "document_id"
        static let userID = "user_id"
        static let parentID = "parent_id"
        static let name = "name"
        static let description = "description"
        static let itemCount = "item_count"
        static let created = "date_created"
        static let lastAccessed = "date_last_accessed"
        static let backgroundColor = "background_color"
        static let backgroundImageURL = "background_image_url"
        static let isShared = "is_shared"
        static let shortLink = "short_link"
    }

    /// Note document keys
    struct Note {
        static let documentID = "document_id"
        static let folderID = "folder_id"
        static let userID = "user_id"
        static let name = "name"
        static let description = "description"
        static let noteType = "note_type"
        static let created = "date_created"
        static let lastAccessed = "date_last_accessed"
        static let lastModified = "date_last_modified"
        static let isShared = "is_shared"
        static let shortLink = "short_link"
        static let tags = "tags"
        static let systemTags = "system_tags"
        static let location = "location"
        static let scans = "scans"
        static let content = "content"
    }

    /// Comment document keys
    struct Comment {
        static let text = "text"
        static let authorName = "author_name"
        static let authorImageURL = "author_image_url"
        static let authorUserID = "author_user_id"
        static let noteUserID = "note_user_id"
        static let noteID = "note_id"
        static let parentCommentID = "parent_comment_id"
        static let created = "created"
        static let deleted = "deleted"
        static let readByUser = "read_by_user"
        static let imageAnnotation = "image_annotation"
    }

    struct CommentImageAnnoation {
        static let imageIndex = "image_index"
        static let xPosition = "x_position"
        static let yPosition = "y_position"
    }

    /// Note location document keys
    struct Location {
        static let name = "name"
        static let latitude = "latitude"
        static let longitude = "longitude"
    }

    /// Thinkers content document keys
    struct ThinkersNoteContent {
        static let scans = "scans"
    }

    /// Photo content document keys
    struct PhotoNoteContent {
        static let photos = "photos"
    }

    struct WhiteboardNoteContent {
        static let whiteboards = "whiteboards"
    }

    struct DocumentNoteContent {
        static let documents = "documents"
    }

    struct VideoNoteContent {
        static let video = "video"
    }

    struct AudioNoteContent {
        static let audio = "audio"
    }

    struct TextNoteContent {
        static let text = "text"
    }

    /// Scan document keys
    struct Scan {
        static let image = "image"
        static let original = "original"
        static let transcriptionText = "transcription_text"
    }

    struct Photo {
        static let image = "image"
        static let original = "original"
    }

    struct Whiteboard {
        static let image = "image"
        static let original = "original"
        static let transcriptionText = "transcription_text"
    }

    struct Document {
        static let image = "image"
        static let original = "original"
        static let transcriptionText = "transcription_text"
    }

    struct Video {
        static let video = "video"
        static let thumbnail = "thumbnail"
        static let transcriptionText = "transcription_text"
    }

    struct Audio {
        static let audio = "audio"
        static let thumbnail = "thumbnail"
        static let transcriptionText = "transcription_text"
    }

    struct Text {
        static let htmlText = "html_text"
    }

    /// Firebase Storage Keys
    struct Storage {
        static let userContent = "user-content"
        static let folderImages = "folder-images"
        static let profileImages = "profile-images"
        static let image = "image"
        static let audio = "audio"
        static let video = "video"
    }

    /// Firebase event logging
    struct Event {
        static let noteCaptured = "note_captured"
    }

    struct EventParameter {
        static let noteType = "note_type"
    }
}
