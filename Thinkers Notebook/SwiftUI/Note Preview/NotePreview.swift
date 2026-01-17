//
//  NotePreview.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/18/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct NotePreview: View {

    private var note: ThinkersNote

    init(note: ThinkersNote) {
        self.note = note
    }

    var body: some View {
        ZStack {

            if let thumbnailName = note.imageThumbnailPath {
                Color.clear
                    .frame(width: 100, height: 100)
                    .background(NoteImage(name: thumbnailName))
            } else {
                Color.secondary
                    .frame(width: 100, height: 100)
            }

            VStack {
                HStack {
                    if note.noteType == NoteType.textNote {
                        if let html = note.htmlText() {
                            Text(stripHTML(fromString: html))
                                .font(.footnote)
                                .padding(.all, 4)
                        } else {
                            Text("Empty Text Note")
                                .font(.footnote)
                                .padding(.all, 4)
                        }
                    }
                    Spacer()
                }
                Spacer()
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Image(note.noteType.badgeName())
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 25, height: 25)
                        .padding(.all, 4)
                }
            }
        }
        .frame(width: 100, height: 100)
        .cornerRadius(6)
        .clipped()
    }

    private func stripHTML(fromString rawString: String) -> String {
        let scanner: Scanner = Scanner(string: rawString)
        var text: NSString? = ""
        var convertedString = rawString
        while !scanner.isAtEnd {
            scanner.scanUpTo("<", into: nil)
            scanner.scanUpTo(">", into: &text)
            convertedString = convertedString.replacingOccurrences(of: "\(text!)>", with: "")
        }
        return convertedString
    }
}
