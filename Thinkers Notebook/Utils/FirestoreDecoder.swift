//
//  FirestoreDecoder.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseFirestore

enum FirestoreDecoder {

    static func userFrom(documentSnapshot: DocumentSnapshot?) -> ThinkersUser? {
        guard let snapshot = documentSnapshot, let data = snapshot.data() else { return nil }
        return ThinkersUser.decode(fromDict: data, documentID: snapshot.documentID)
    }

    static func foldersFrom(query: QuerySnapshot?) -> [ThinkersFolder]? {
        guard let snapshot = query else { return nil }
        return snapshot.documents.compactMap({ ThinkersFolder.decode(fromDict: $0.data(), documentID: $0.documentID) })
    }

    static func folderFrom(documentSnapshot: DocumentSnapshot?) -> ThinkersFolder? {
        guard let snapshot = documentSnapshot, let data = snapshot.data() else { return nil }
        return ThinkersFolder.decode(fromDict: data, documentID: snapshot.documentID)
    }

    static func notesFrom(query: QuerySnapshot?) -> [ThinkersNote]? {
        guard let snapshot = query else { return nil }
        return snapshot.documents.compactMap({ ThinkersNote.decode(fromDict: $0.data(), documentID: $0.documentID) })
    }

    static func noteFrom(documentSnapshot: DocumentSnapshot?) -> ThinkersNote? {
        guard let snapshot = documentSnapshot, let data = snapshot.data() else { return nil }
        return ThinkersNote.decode(fromDict: data, documentID: snapshot.documentID)
    }

    static func commentsFrom(query: QuerySnapshot?) -> [ThinkersComment]? {
        guard let snapshot = query else { return nil }
        return snapshot.documents.compactMap({ ThinkersComment.decode(fromDict: $0.data(), documentID: $0.documentID) })
    }

    static func announcements(query: QuerySnapshot?) -> [Announcement]? {
        guard let snapshot = query else { return nil }
        return snapshot.documents.compactMap({ Announcement.decode(fromDict: $0.data(), documentID: $0.documentID) })
    }
}
