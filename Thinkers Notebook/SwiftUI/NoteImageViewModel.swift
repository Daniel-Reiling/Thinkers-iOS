//
//  NoteImageViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import Combine

class NoteImageViewModel: ObservableObject {

    @Published var note: ThinkersNote?

    init(note: ThinkersNote? = nil) {
        self.note = note
    }
}
