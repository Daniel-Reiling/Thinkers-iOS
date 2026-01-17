//
//  NoteGridView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/18/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct NoteGridView: View {

    var note: ThinkersNote

    var body: some View {
        VStack(alignment: .leading) {

            NotePreview(note: note)

            Text(note.name)
                .font(.body)
                .lineLimit(1)

            Text(note.created.noteDateDisplay)
                .font(.footnote)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
    }
}
