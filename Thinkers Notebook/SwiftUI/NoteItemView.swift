//
//  NoteItemView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct NoteItemView: View {

    @ObservedObject var viewModel: NoteImageViewModel
    @State var image: UIImage?

    init(viewModel: NoteImageViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        Image(uiImage: image ?? UIImage())
            .resizable()
            .aspectRatio(contentMode: .fill)
            .background(Color.secondary)
    }
}
