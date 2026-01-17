//
//  QuickCaptureGridView.swift
//  WidgetsExtension
//
//  Created by Daniel Reiling on 9/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct QuickCaptureGridView: View {

    let entry: QuickCaptureGridTimelineProvider.Entry

    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                FlexibleIcon(imageName: "capture_notebook", title: "Notebook", url: GlobalConstants.UniversalLinks.captureThinkers)
                Spacer()
                FlexibleIcon(imageName: "capture_photo", title: "Photo", url: GlobalConstants.UniversalLinks.capturePhoto)
                Spacer()
                FlexibleIcon(imageName: "capture_document", title: "Document", url: GlobalConstants.UniversalLinks.captureDocument)
                Spacer()
                FlexibleIcon(imageName: "capture_whiteboard", title: "Whiteboard", url: GlobalConstants.UniversalLinks.captureWhiteboard)
                Spacer()
            }
            Spacer()
            HStack {
                Spacer()
                FlexibleIcon(imageName: "capture_text", title: "Text", url: GlobalConstants.UniversalLinks.captureText)
                Spacer()
                FlexibleIcon(imageName: "capture_audio", title: "Audio", url: GlobalConstants.UniversalLinks.captureAudio)
                Spacer()
                FlexibleIcon(imageName: "capture_video", title: "Video", url: GlobalConstants.UniversalLinks.captureVideo)
                Spacer()
                FlexibleIcon(imageName: "create_folder", title: "Folder", url: GlobalConstants.UniversalLinks.newFolder)
                Spacer()
            }
            Spacer()
        }
    }

    func backgroundColor(for captureType: QuickCaptureType) -> UIColor {
        switch captureType {
        case .thinkers: return UIColor(red: 0.98, green: 0.66, blue: 0.24, alpha: 1.00)
        case .photo: return UIColor(red: 0.20, green: 0.78, blue: 0.35, alpha: 1.00)
        case .document: return UIColor(red: 0.01, green: 0.48, blue: 1.00, alpha: 1.00)
        case .whiteboard: return UIColor(red: 0.69, green: 0.32, blue: 0.87, alpha: 1.00)
        case .text: return UIColor(red: 1.00, green: 0.80, blue: 0.01, alpha: 1.00)
        case .audio: return UIColor(red: 1.00, green: 0.17, blue: 0.33, alpha: 1.00)
        case .video: return UIColor(red: 1.00, green: 0.23, blue: 0.18, alpha: 1.00)
        default: return UIColor(red: 0.98, green: 0.66, blue: 0.24, alpha: 1.00)
        }
    }
}

struct FlexibleIcon: View {

    let imageName: String
    let title: String
    let url: String

    var body: some View {
        Link(destination: URL(string: url) ?? URL(string: GlobalConstants.UniversalLinks.mainPage)!, label: {
            Image(imageName)
                .resizable()
                .aspectRatio(1, contentMode: .fit)
        })
    }
}
