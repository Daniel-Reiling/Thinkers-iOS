//
//  ObserverRegistration.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class ObserverRegistration {

    // MARK: - Private Properties
    private var onRemove: (() -> Void)?

    // MARK: - Initializers
    init(onRemove: @escaping () -> Void) {
        self.onRemove = onRemove
    }

    deinit {
        remove()
    }

    // MARK: - Public Methods
    func remove() {
        onRemove?()
    }
}
