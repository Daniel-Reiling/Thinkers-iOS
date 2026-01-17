//
//  InitialOnboardingContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct InitialOnboardingContentView: View {

    var onLogin: (() -> Void)?
    var onGetStarted: (() -> Void)?

    var body: some View {
        
        VStack {

            VStack(spacing: 20) {

                Text("The App for Thinkers")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Capture, organize, and collaborate like never before.")
                    .font(.headline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(width: 260)
            }

            Spacer()

            Color.gray
                .cornerRadius(10)
                .clipped()

            Spacer(minLength: 20)

            VStack(spacing: 20) {

                Button(action: {
                    self.onGetStarted?()
                }, label: {
                    ZStack {
                        Color.orange

                        Text("Start Capturing")
                            .font(.body)
                            .fontWeight(.medium)
                    }
                    .frame(height: 50)
                    .cornerRadius(6.0)
                })
                .buttonStyle(PlainButtonStyle())

                Button(action: {
                    self.onLogin?()
                }, label: {
                    ZStack {
                        Color.secondary

                        Text("Login")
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
