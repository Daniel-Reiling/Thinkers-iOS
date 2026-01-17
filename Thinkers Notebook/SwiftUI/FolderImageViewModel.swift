//
//  FolderImageViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/21/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import Combine

class FolderImageViewModel: ObservableObject {
    @Published var folder: ThinkersFolder?

    init(folder: ThinkersFolder? = nil) {
        self.folder = folder
    }
}
