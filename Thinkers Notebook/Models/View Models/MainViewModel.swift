//
//  MainViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation
import FirebaseFirestore

class MainViewModel: ObservableObject {

    // MARK: - Observable Properties
    @Published var user: ThinkersUser?
    @Published var folders: [ThinkersFolder] = []
    @Published var notes: [ThinkersNote] = []
    @Published var comments: [ThinkersComment] = []

    // MARK: - Public Properties
    var folderAndNotesLoaded: Bool {
        return notesLoaded && foldersLoaded
    }

    // MARK: - Private Properties
    private var listeners: [ListenerRegistration] = []
    private var notesLoaded = false
    private var foldersLoaded = false

    // MARK: - Initializers
    init() {
        startUpdatingUser()
        startUpdatingFolders()
        startUpdatingNotes()
        startUpdatingComments()
    }

    deinit {
        listeners.forEach({ $0.remove() })
    }

    private func startUpdatingUser() {
        listeners.append(
            Firestore.firestore()
                .collection(FirebaseKeys.Collections.users)
                .document(UserManager.userID)
                .addSnapshotListener({ [weak self] documentSnapshot, error in
                    guard let self = self else { return }

                    if let error = error {
                        Logger.log(level: .error, "Could not get user from Firestore: \(error.localizedDescription)")
                        return
                    }

                    guard let user = FirestoreDecoder.userFrom(documentSnapshot: documentSnapshot) else { return }
                    self.user = user
                })
        )
    }

    private func startUpdatingFolders() {
        listeners.append(
            Firestore.firestore()
                .collection(FirebaseKeys.Collections.folders)
                .whereField(FirebaseKeys.Folder.userID, isEqualTo: UserManager.userID)
                .addSnapshotListener({ [weak self] (querySnapshot, error) in
                    guard let self = self else { return }

                    if let error = error {
                        Logger.log(level: .error, "Could not get folders from Firestore: \(error.localizedDescription)")
                        return
                    }

                    guard let folders = FirestoreDecoder.foldersFrom(query: querySnapshot) else { return }
                    self.foldersLoaded = true
                    self.folders = folders
                })
        )
    }

    private func startUpdatingNotes() {
        listeners.append(
            Firestore.firestore()
                .collection(FirebaseKeys.Collections.notes)
                .whereField(FirebaseKeys.Note.userID, isEqualTo: UserManager.userID)
                .addSnapshotListener({ [weak self] (querySnapshot, error) in
                    guard let self = self else { return }

                    if let error = error {
                        Logger.log(level: .error, "Could not get notes from Firestore: \(error.localizedDescription)")
                        return
                    }

                    guard let notes = FirestoreDecoder.notesFrom(query: querySnapshot) else { return }
                    self.notesLoaded = true
                    self.notes = notes
                })
        )
    }

    private func startUpdatingComments() {
        listeners.append(
            Firestore.firestore().collection(FirebaseKeys.Collections.comments)
                .whereField(FirebaseKeys.Comment.noteUserID, isEqualTo: UserManager.userID)
                .addSnapshotListener { [weak self] (querySnapshot, error) in
                    guard let self = self else { return }

                    if let error = error {
                        Logger.log(level: .error, "Could not get comments from Firestore: \(error.localizedDescription)")
                        return
                    }

                    guard let querySnapshot = querySnapshot else { return }
                    let comments = querySnapshot.documents.compactMap({ ThinkersComment.decode(fromDict: $0.data(), documentID: $0.documentID) })
                    self.comments = comments
            }
        )
    }
}
