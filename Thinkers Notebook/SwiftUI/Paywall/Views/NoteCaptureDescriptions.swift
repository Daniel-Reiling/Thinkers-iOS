//
//  NoteCaptureDescriptions.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct NoteCaptureDescriptions: View {

    var body: some View {
        VStack(spacing: 20) {

            Text("6 Capture Options")
                .font(.title)
                .fontWeight(.bold)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.center)

            HStack(spacing: 10) {
                Spacer()
                CaptureFeatureView(imageName: "iphone", title: "No keyboard needed")
                Spacer()
                CaptureFeatureView(imageName: "infinity", title: "Unlimited captures")
                Spacer()
                CaptureFeatureView(imageName: "square.stack.fill", title: "Quick capture widgets")
                Spacer()
            }

            HStack {
                Spacer()
                CaptureDescriptionView(imageName: "capture_notebook", title: "Notebook")
                Spacer()
                CaptureDescriptionView(imageName: "capture_audio", title: "Audio")
                Spacer()
            }
            HStack {
                Spacer()
                CaptureDescriptionView(imageName: "capture_video", title: "Video")
                Spacer()
                CaptureDescriptionView(imageName: "capture_photo", title: "Photo")
                Spacer()
            }
            HStack {
                Spacer()
                CaptureDescriptionView(imageName: "capture_document", title: "Document")
                Spacer()
                CaptureDescriptionView(imageName: "capture_whiteboard", title: "Whiteboard")
                Spacer()
            }
        }
    }
}

struct CaptureDescriptionView: View {

    var imageName: String
    var title: String

    var body: some View {
        ZStack {
            Color(UIColor.secondarySystemBackground)
            VStack {
                Image(imageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                Text(title)
            }
            .padding(.vertical)
        }
        .cornerRadius(6)
        .clipped()
    }
}

struct CaptureFeatureView: View {

    var imageName: String
    var title: String

    var body: some View {
        VStack {
            Image(systemName: imageName)
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .foregroundColor(.secondary)
                .frame(width: 30, height: 30)

            Text(title)
                .font(.body)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)

            Spacer()
        }
    }
}
