//
//  ActivityContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/19/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct ActivityContentView: View {

    @ObservedObject var activityViewModel = ActivityViewModel()

    func sectionHeader(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.headline)
                .fontWeight(.bold)

            Spacer()

            Text("See All")
        }.background(Color.white)
    }

    func note(for comment: ThinkersComment) -> ThinkersNote? {
        return Server.mainViewModel.notes.first(where: { $0.documentID == comment.noteID })
    }

    var body: some View {

        NavigationView {

            List {
                Section(header: sectionHeader("Comments")) {
                    ForEach(activityViewModel.comments, id: \.documentID) { comment in
                        NavigationLink(destination: Text(comment.text)) {
                            CommentRow(comment: comment, note: note(for: comment))
                        }
                        .listRowBackground((comment.readByUser ?? false) ? Color.clear : Color(UIColor.systemOrange.withAlphaComponent(0.1)))
                    }
                }
                
            }
            .listStyle(PlainListStyle())
            .navigationBarTitle("Messages", displayMode: .large)
            .navigationBarItems(trailing:
                Button(action: {
                    print("Hello")
                }, label: {
                    Image(systemName: "ellipsis")
                })
            )

        }
    }
}
