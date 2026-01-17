//
//  FolderContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/18/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import SwiftUI

@available(iOS 14.0, *)
struct FolderContentView: View {

    @ObservedObject var folderViewModel = Server.mainViewModel

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var items: [FolderDisplayable] {
        let items: [FolderDisplayable] = folderViewModel.folders + folderViewModel.notes
        return items
    }

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(items, id: \.documentID) { item in
                        NavigationLink(destination: Text("Here")) {

                            if let note = item as? ThinkersNote {

                                NoteGridView(note: note)
                                    .contextMenu {
                                        Button(action: {
                                            print("Deleted")
                                        }, label: {
                                            Text("Delete")
                                                .foregroundColor(.red)
                                            Image(systemName: "trash")
                                                .foregroundColor(.red)
                                        })
                                        .foregroundColor(.red)
                                        .buttonStyle(PlainButtonStyle())
                                    }

                            } else if let folder = item as? ThinkersFolder {
                                FolderGridView(folder: folder)
                            }

                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal)
            }
            .navigationBarTitle("Stuffs")
        }
    }
}
