//
//  CommentsLargeFamilyView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct CommentsLargeFamilyView: View {

    let entry: CommentsTimelineProvider.Entry

    var totalCommentsToShow: Int {
        min(entry.comments.count, 4)
    }

    var linkURL: URL? {
        URL(string: GlobalConstants.UniversalLinks.messagesPage)
    }

    var body: some View {
        ZStack {
            if entry.comments.isEmpty {
                Text("No comments")
            } else {
                ZStack {

                    Image("thinkers_note_icon")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundColor(Color.primary)
                        .aspectRatio(contentMode: .fit)
                        .opacity(0.05)
                        .padding(.all, 60)

                    VStack(alignment: .leading) {
                        Spacer()
                        ForEach(0..<totalCommentsToShow) { index in
                            Link(destination: linkToMessage(entry.comments[index].documentID)) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {

                                        Text(entry.comments[index].authorName)
                                            .font(.footnote)
                                            .fontWeight(.bold)
                                            .opacity(0.5)
                                            .lineLimit(1)

                                        Text(entry.comments[index].text)
                                            .font(.body)
                                            .fontWeight(.bold)
                                            .lineLimit(2)
                                    }

                                    Spacer(minLength: 10)

                                    if let note = entry.comments[index].recentNote {
                                        Color.clear
                                            .background(WidgetNoteImage(recentNote: note))
                                            .clipShape(ContainerRelativeShape())
                                            .aspectRatio(1, contentMode: .fit)
                                    } else {
                                        Color.gray
                                            .clipShape(ContainerRelativeShape())
                                            .aspectRatio(1, contentMode: .fit)
                                    }
                                }
                            }
                            Spacer()
                        }
                    }
                    .padding(.all, 10)
                }
            }
        }
    }

    private func linkToMessage(_ messageID: String) -> URL {
        return URL(string: "https://mythinkers.app/message?messageid=\(messageID)") ??
            URL(string: "https://mythinkers.app/messages")!
    }
}
