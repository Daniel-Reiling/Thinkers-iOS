//
//  OnboardingSuccessContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct OnboardingSuccessContentView: View {

    var folder: TemporaryOnboaringFolder
    var note: TemporaryOnboardingNote
    var onCreateAnAccount: (() -> Void)?

    var body: some View {

        VStack {

            VStack(spacing: 10) {

                Text("That's It!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
            }

            Spacer()

            VStack(spacing: 10) {

                Text("Now go view, edit, or share your idea.")
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)

                Button(action: {
                    self.onCreateAnAccount?()
                }, label: {
                    ZStack {
                        Color.orange

                        Text("Create An Account")
                            .font(.body)
                            .fontWeight(.medium)
                    }
                    .frame(height: 50)
                    .cornerRadius(6.0)
                })
                .buttonStyle(PlainButtonStyle())
            }
            .foregroundColor(.white)
        }
        .padding()
    }
}
