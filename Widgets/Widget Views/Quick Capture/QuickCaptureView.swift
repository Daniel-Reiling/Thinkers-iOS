//
//  QuickCaptureView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct QuickCaptureView: View {

    let entry: QuickCaptureTimelineProvider.Entry

    var backgroundColor: UIColor {
        switch entry.captureType {
        case .thinkers: return UIColor(red: 0.98, green: 0.66, blue: 0.24, alpha: 1.00)
        case .photo: return UIColor(red: 0.20, green: 0.78, blue: 0.35, alpha: 1.00)
        case .document: return UIColor(red: 0.01, green: 0.48, blue: 1.00, alpha: 1.00)
        case .whiteboard: return UIColor(red: 0.69, green: 0.32, blue: 0.87, alpha: 1.00)
        case .text: return UIColor(red: 1.00, green: 0.80, blue: 0.01, alpha: 1.00)
        case .audio: return UIColor(red: 1.00, green: 0.17, blue: 0.33, alpha: 1.00)
        case .video: return UIColor(red: 1.00, green: 0.23, blue: 0.18, alpha: 1.00)
        case .folder: return UIColor(red: (101 / 255), green: (142 / 255), blue: (156 / 255), alpha: 1.00)
        default: return UIColor(red: 0.98, green: 0.66, blue: 0.24, alpha: 1.00)
        }
    }

    var title: String {
        switch entry.captureType {
        case .thinkers: return "Notebook Note"
        case .video: return "Video Note"
        case .audio: return "Audio Note"
        case .document: return "Document Note"
        case .whiteboard: return "Whiteboard Note"
        case .text: return "Text Note"
        case .photo: return "Photo Note"
        case .folder: return "New Folder"
        default: return "THINKERS Note"
        }
    }

    var subtitle: String {
        switch entry.captureType {
        case .folder: return "Create"
        default: return "Capture"
        }
    }

    var icon: String {
        switch entry.captureType {
        case .thinkers: return "notebook_note_icon"
        case .video: return "video_note_icon"
        case .audio: return "audio_note_icon"
        case .document: return "document_note_icon"
        case .whiteboard: return "whiteboard_note_icon"
        case .text: return "text_note_icon"
        case .photo: return "photo_note_icon"
        case .folder: return "folder_icon"
        default: return "thinkers_note_icon"
        }
    }

    var deeplinkURL: String {
        switch entry.captureType {
        case .thinkers: return GlobalConstants.UniversalLinks.captureThinkers
        case .video: return GlobalConstants.UniversalLinks.captureVideo
        case .audio: return GlobalConstants.UniversalLinks.captureAudio
        case .document: return GlobalConstants.UniversalLinks.captureDocument
        case .whiteboard: return GlobalConstants.UniversalLinks.captureWhiteboard
        case .text: return GlobalConstants.UniversalLinks.captureText
        case .photo: return GlobalConstants.UniversalLinks.capturePhoto
        case .folder: return GlobalConstants.UniversalLinks.newFolder
        default: return ""
        }
    }

    var body: some View {

        ZStack {

            Color(backgroundColor)

            LinearGradient(gradient: Gradient(colors: [Color.white.opacity(0.16), Color.white.opacity(0)]), startPoint: .topLeading, endPoint: .bottom)

            HStack {
                VStack(alignment: .leading) {

                    Image(icon)
                        .resizable()
                        .renderingMode(.template)
                        .foregroundColor(.white)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 60, height: 60)
                        .shadow(color: Color.black.opacity(0.3), radius: 6.0, x: 0, y: 0)

                    Spacer()

                    VStack(alignment: .leading) {
                        Text(subtitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .opacity(0.8)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)

                        Text(title)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                }
                Spacer()
            }
            .padding(.all, 14)
            .widgetURL(URL(string: deeplinkURL))
        }
    }
}
