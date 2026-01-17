//
//  CommentRow.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/19/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct CommentRow: View {

    let comment: ThinkersComment
    let note: ThinkersNote?
    
    var body: some View {

        HStack {

            if let note = note {
                NotePreview(note: note)
            } else {
                Color.secondary
            }

            VStack(alignment: .leading, spacing: 10) {

                VStack(alignment: .leading, spacing: 4) {

                    HStack {
                        UserImage(imageURL: comment.authorImageURL, name: comment.authorName)
                            .frame(width: 30, height: 30)

                        Text(comment.authorName ?? "")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }

                    Text(comment.created.noteDateTimeDisplay)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                Text(comment.text)
                    .lineLimit(2)

                Spacer()
            }
            .padding(.leading, 16)
        }
        .padding(.vertical)
    }
}
