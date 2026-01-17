//
//  RecentNotesSmallFamilyView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct RecentNotesSmallFamilyView: View {

    let entry: RecentsNotesTimelineProvider.Entry
    var imageLoader = ImageLoader()

    @ViewBuilder
    var thumbnail: some View {
        ZStack {
            if let firstNote = entry.recentNotes.first {
                WidgetNoteImage(recentNote: firstNote)
            } else {
                Color(UIColor(red: 0.98, green: 0.66, blue: 0.24, alpha: 1.00))
            }
        }
    }

    func imageName(for type: String?) -> String {
        guard let type = type else { return "" }
        switch type {
        case "NoteTypeThinkers": return "capture_thinkers"
        case "NoteTypePhoto": return "capture_photo"
        case "NoteTypeDocument": return "capture_document"
        case "NoteTypeWhiteboard": return "capture_whiteboard"
        case "NoteTypeText": return "capture_text"
        case "NoteTypeVideo": return "capture_video"
        case "NoteTypeAudio": return "capture_audio"
        default: return ""
        }
    }

    var linkURL: URL? {
        if let note = entry.recentNotes.first {
            return URL(string: "https://mythinkers.app/note?noteid=\(note.documentID)")
        }
        return nil
    }

    var body: some View {
        ZStack {

            LinearGradient(gradient: Gradient(colors: [Color.black.opacity(0), Color(UIColor(red: 0.11, green: 0.11, blue: 0.12, alpha: 1.00)).opacity(0.9)]), startPoint: .center, endPoint: .bottom)

            VStack(alignment: .leading) {

                HStack {
                    Spacer()
                    Image(imageName(for: entry.recentNotes.first?.noteType))
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 30, height: 30)
                }

                Spacer()

                Text(entry.recentNotes.first?.name ?? "No recent notes")
                    .font(.footnote)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(2)
            }
            .padding(.all, 10)
            .widgetURL(linkURL)
        }
        .background(thumbnail)
    }
}
