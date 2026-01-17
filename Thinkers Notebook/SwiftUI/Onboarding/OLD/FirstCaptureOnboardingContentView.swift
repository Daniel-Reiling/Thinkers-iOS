//
//  FirstCaptureOnboardingContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct FirstCaptureOnboardingContentView: View {

    var onTypeSelected: ((NoteType) -> Void)?

    let captureOptions: [NoteType] = [
        .photoNote,
        .audioNote,
        .videoNote,
        .whiteboardNote,
        .documentNote,
        .thinkersNote
    ]

    var body: some View {

        VStack(alignment: .leading, spacing: 50) {

            VStack(alignment: .leading, spacing: 10) {

                Text("Capture your Idea")
                    .font(.system(size: 20.0, weight: .bold))

                Text("Select a type of capture below and start capturing your ideas.")
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
            }

            VStack {
                HStack {
                    Spacer()
                    CaptureOptionView(noteType: captureOptions[0])
                        .onTapGesture {
                            self.onTypeSelected?(self.captureOptions[0])
                        }
                    Spacer()
                    CaptureOptionView(noteType: captureOptions[1])
                        .onTapGesture {
                            self.onTypeSelected?(self.captureOptions[1])
                        }
                    Spacer()
                }
                HStack {
                    Spacer()
                    CaptureOptionView(noteType: captureOptions[2])
                        .onTapGesture {
                            self.onTypeSelected?(self.captureOptions[2])
                        }
                    Spacer()
                    CaptureOptionView(noteType: captureOptions[3])
                        .onTapGesture {
                            self.onTypeSelected?(self.captureOptions[3])
                        }
                    Spacer()
                }
                HStack {
                    Spacer()
                    CaptureOptionView(noteType: captureOptions[4])
                        .onTapGesture {
                            self.onTypeSelected?(self.captureOptions[4])
                        }
                    Spacer()
                    CaptureOptionView(noteType: captureOptions[5])
                        .onTapGesture {
                            self.onTypeSelected?(self.captureOptions[5])
                        }
                    Spacer()
                }
            }

            HStack {
                Spacer()
            }

            Spacer()
        }
        .padding()
        .navigationBarTitle("", displayMode: .inline)
    }
}

struct CaptureOptionView: View {

    var noteType: NoteType

    var body: some View {

        VStack {
            Image(uiImage: noteType.badge() ?? UIImage())
                .resizable()
                .aspectRatio(contentMode: .fit)

            Text(noteType.title())
                .font(.headline)
                .fontWeight(.semibold)
        }

    }
}
