//
//  NotePreviewImage.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/19/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct NotePreviewImage: View {

    var note: ThinkersNote

    var body: some View {
        ZStack {
            if note.imageThumbnailPath != nil {
                StorageImage(imageName: note.imageThumbnailPath ?? "")
            }

            if note.imageThumbnailPath == nil {
                Image("what2")
            }
        }
    }
}
