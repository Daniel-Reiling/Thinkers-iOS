//
//  MapViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation
import FirebaseFirestore

class MapViewModel {

    // MARK: - Public Properties
    var notesUpdated: (([ThinkersNote]) -> Void)?

    // MARK: - Private Properties
    private var cancellables: [AnyCancellable] = []

    // MARK: - Initializer
    init() {
        loadNotes()
    }

    private func loadNotes() {
        cancellables.append(
            Server.mainViewModel.$notes.sink(receiveValue: { [weak self] notes in
                DispatchQueue.main.async { [weak self] in
                    self?.notesUpdated?(notes.filter({ $0.location != nil }))
                }
            })
        )
    }
}
