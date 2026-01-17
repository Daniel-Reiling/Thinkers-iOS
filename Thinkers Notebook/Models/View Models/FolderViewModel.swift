//
//  FolderViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/21/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation
import FirebaseFirestore

class FolderViewModel: ObservableObject {

    @Published var folder: ThinkersFolder
    @Published var folders: [ThinkersFolder] = []
    @Published var notes: [ThinkersNote] = []

    private var cancellables: [AnyCancellable] = []

    init(folder: ThinkersFolder) {
        self.folder = folder
        startUpdatingFolders()
        startUpdatingNotes()
    }

    private func startUpdatingFolders() {
        cancellables.append(
            Server.mainViewModel.$folders.sink(receiveValue: { [weak self] folders in
                guard let self = self else { return }

                // Update main folder
                if let thisFolder = folders.first(where: { $0.documentID == self.folder.documentID}) {
                    self.folder = thisFolder
                }

                // Update all folders
                self.folders = folders.filter({ $0.parentID == self.folder.documentID })
            })
        )
    }

    private func startUpdatingNotes() {
        cancellables.append(
            Server.mainViewModel.$notes.sink(receiveValue: { [weak self] notes in
                guard let self = self else { return }
                self.notes = notes.filter({ $0.folderID == self.folder.documentID })
            })
        )
    }
}
