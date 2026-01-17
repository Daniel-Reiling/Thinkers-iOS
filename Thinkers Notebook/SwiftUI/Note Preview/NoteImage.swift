//
//  NoteImage.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/18/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import SwiftUI

struct NoteImage: View {

    @ObservedObject private var noteImageLoader = NoteImageLoader()

    init(name: String) {
        noteImageLoader.load(imageName: name)
    }

    var body: some View {
        Image(uiImage: noteImageLoader.downloadedImage ?? UIImage())
            .resizable()
            .aspectRatio(contentMode: .fill)
    }
}
