//
//  FolderGridView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/18/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct FolderGridView: View {

    var folder: ThinkersFolder

    var body: some View {
        VStack(alignment: .leading) {
            FolderView(folderImageViewModel: FolderImageViewModel(folder: folder))

            Text(folder.name)
                .font(.body)
                .lineLimit(1)

            Text("\(folder.itemCount ?? 0)")
                .lineLimit(1)
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}
