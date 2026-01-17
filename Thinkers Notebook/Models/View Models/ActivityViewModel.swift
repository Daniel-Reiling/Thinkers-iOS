//
//  ActivityViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/19/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseFirestore

class ActivityViewModel: ObservableObject {

    // MARK: - Public Properties
    @Published var comments: [ThinkersComment] = []
    @Published var announcments: [Announcement] = []

    var unreadComments: [ThinkersComment] {
        return comments.filter({ ($0.readByUser ?? false) == false })
    }

    var readComments: [ThinkersComment] {
        return comments.filter({ ($0.readByUser ?? false) == true })
    }

    // MARK: - Private Properties
    private var listeners: [ListenerRegistration] = []

    // MARK: - Initializers
    init() {
        startUpdatingComments()
        startUpdatingAnnouncements()
    }

    // MARK: - Private Methods
    private func startUpdatingComments() {
        listeners.append(
            Firestore.firestore().collection(FirebaseKeys.Collections.comments)
                .whereField(FirebaseKeys.Comment.noteUserID, isEqualTo: UserManager.userID)
                .addSnapshotListener({ (querySnapshot, error) in

                    if let error = error {
                        Logger.error(error)
                        return
                    }

                    guard var comments = FirestoreDecoder.commentsFrom(query: querySnapshot) else {
                        return
                    }

                    comments.sort(by: { $0.created > $1.created })

                    self.comments = comments
                })
        )
    }

    private func startUpdatingAnnouncements() {
        listeners.append(
            Firestore.firestore().collection(FirebaseKeys.Collections.announcements)
                .whereField(Announcement.FirebaseKeys.isPublished, isEqualTo: true)
                .addSnapshotListener({ (query, error) in

                    if let error = error {
                        Logger.error(error)
                        return
                    }

                    guard let newAnnouncments = FirestoreDecoder.announcements(query: query) else { return }

                    self.announcments = newAnnouncments
                })
        )
    }
}
