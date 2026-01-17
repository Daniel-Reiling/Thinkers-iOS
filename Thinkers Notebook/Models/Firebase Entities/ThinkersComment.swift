//
//  ThinkersComment.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersComment {

    let schemaVersion = 1

    var documentID: String

    var text: String
    var noteID: String
    var noteUserID: String
    var created: Date

    var authorName: String?
    var authorImageURL: String?
    var authorUserID: String?
    var parentCommentID: String?
    var deleted: Date?
    var readByUser: Bool?

    var imageAnnotation: CommentImageAnnoation?
}

// MARK: - Comparable
extension ThinkersComment: Hashable, Comparable {

    func hash(into hasher: inout Hasher) {
        hasher.combine(documentID)
    }

    static func < (lhs: ThinkersComment, rhs: ThinkersComment) -> Bool {
        lhs.created < rhs.created
    }

    static func == (lhs: ThinkersComment, rhs: ThinkersComment) -> Bool {
        return lhs.documentID == rhs.documentID
    }
}

// MARK: - Decoding
extension ThinkersComment: FirebaseModel {

    static func decode(fromDict dict: [String: Any], documentID: String) -> ThinkersComment? {

        // If schemaVersion does not exist attempt to decode for first schema version
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else {
            return decodeSchemaVersion1(dict, documentID)
        }

        // Decode note based on which schema version is present
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict, documentID)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any], _ documentID: String) -> ThinkersComment? {
        do {
            let documentID = documentID
            let text = try dict.string(FirebaseKeys.Comment.text)
            let authorName = try dict.stringOptional(FirebaseKeys.Comment.authorName)
            let authorImageURL = try dict.stringOptional(FirebaseKeys.Comment.authorImageURL)
            let authorUserID = try dict.stringOptional(FirebaseKeys.Comment.authorUserID)
            let noteID = try dict.string(FirebaseKeys.Comment.noteID)
            let noteUserID = try dict.string(FirebaseKeys.Comment.noteUserID)
            let parentCommentID = try dict.stringOptional(FirebaseKeys.Comment.parentCommentID)
            let created = try dict.date(FirebaseKeys.Comment.created)
            let deleted = try dict.dateOptional(FirebaseKeys.Comment.deleted)
            let readByUser = try dict.boolOptional(FirebaseKeys.Comment.readByUser)

            var imageAnnotation: CommentImageAnnoation?
            if let annotationSubDict = try dict.subDictOptional(FirebaseKeys.Comment.imageAnnotation) {
                imageAnnotation = CommentImageAnnoation.decode(fromDict: annotationSubDict)
            }

            return ThinkersComment(documentID: documentID,
                                   text: text,
                                   noteID: noteID,
                                   noteUserID: noteUserID,
                                   created: created,
                                   authorName: authorName,
                                   authorImageURL: authorImageURL,
                                   authorUserID: authorUserID,
                                   parentCommentID: parentCommentID,
                                   deleted: deleted,
                                   readByUser: readByUser,
                                   imageAnnotation: imageAnnotation)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersComment {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Comment.text: text,
        FirebaseKeys.Comment.authorName: authorName as Any,
        FirebaseKeys.Comment.authorImageURL: authorImageURL as Any,
        FirebaseKeys.Comment.noteUserID: noteUserID,
        FirebaseKeys.Comment.authorUserID: authorUserID as Any,
        FirebaseKeys.Comment.noteID: noteID as Any,
        FirebaseKeys.Comment.parentCommentID: parentCommentID as Any,
        FirebaseKeys.Comment.created: created,
        FirebaseKeys.Comment.deleted: deleted as Any,
        FirebaseKeys.Comment.readByUser: readByUser as Any,
        FirebaseKeys.Comment.imageAnnotation: imageAnnotation?.encode() as Any
    ]}
}
