//
//  MainFolderViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/21/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation
import FirebaseFirestore

class MainFolderViewModel: ObservableObject {

    var folder: ThinkersFolder {
        return ThinkersFolder(documentID: "",
                              parentID: nil,
                              userID: UserManager.userID,
                              name: "INBOX",
                              description: "This is your main folder.",
                              itemCount: nil,
                              created: Date(),
                              lastAccessed: Date(),
                              backgroundColor: .defaultFolderColor(),
                              backgroundImageURL: nil,
                              isShared: false,
                              shortLink: nil)
    }

    @Published var notes: [ThinkersNote] = []

    private var listeners: [ListenerRegistration] = []

    init() {
        startUpdatingNotes()
    }

    deinit {
        listeners.forEach({ $0.remove() })
    }

    private func startUpdatingNotes() {
        listeners.append(
            Firestore.firestore()
                .collection(FirebaseKeys.Collections.notes)
                .whereField(FirebaseKeys.Note.userID, isEqualTo: UserManager.userID)
                .addSnapshotListener({ [weak self] (querySnapshot, error) in

                    if let error = error {
                        Logger.error(error)
                        return
                    }

                    guard let notes = FirestoreDecoder.notesFrom(query: querySnapshot) else { return }
                    self?.notes = notes.filter({ $0.folderID == nil }).sorted(by: { $0.created > $1.created })
                })
        )
    }
}
