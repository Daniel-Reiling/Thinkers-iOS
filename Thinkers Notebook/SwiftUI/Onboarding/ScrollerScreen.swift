//
//  ScrollerScreen.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/16/24.
//  Copyright © 2024 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct ScrollerScreen: View {
    
    let step: OnboardingStep
    let onCompleted: () -> Void
    
    var body: some View {
        switch step {
        case .welcome:
            EmptyView()
        case .scroller1:
            ScrollerScreenContentView(
                image: "mockup_2",
                title: "Capture Ideas in any Format",
                subtitle: "Audio, Video, Document, Whiteboard, you name it...",
                onPress: onCompleted
            )
        case .scroller2:
            ScrollerScreenContentView(
                image: "mockup_3",
                title: "Share & Collaborate",
                subtitle: "Share with anyone using any device",
                onPress: onCompleted
            )
        case .scroller3:
            ScrollerScreenContentView(
                image: "mockup_4",
                title: "Smart Search",
                subtitle: "Find notes instantly with A.I. powered smart search ",
                onPress: onCompleted
            )
        case .scroller4:
            ScrollerScreenContentView(
                image: "mockup_5",
                title: "Notes On-The-Go",
                subtitle: "Location aware notes for easier access anywhere you are",
                onPress: onCompleted
            )
        case .scroller5:
            ScrollerScreenContentView(
                image: "mockup_1",
                title: "Personalized Organization",
                subtitle: "Customize your folders and organization style",
                onPress: onCompleted
            )
        case .scroller6:
            ScrollerScreenContentView(
                image: "mockup_6",
                title: "Capture ideas in seconds",
                subtitle: "iOS Widgets to capture notes anywhere quickly",
                onPress: onCompleted
            )
        case .scroller7:
            ScrollerScreenReviewsView(onPress: onCompleted)
        }
    }
}

struct ScrollerScreenContentView: View {
    
    let image: String
    let title: String
    let subtitle: String
    let onPress: () -> Void
    
    var body: some View {
        VStack {
            Image(image)
                .resizable()
                .aspectRatio(contentMode: .fit)
            
            Spacer()
            
            VStack {
                Text(title)
                    .font(.title3)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                
                Text(subtitle)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(.vertical)
            
            Spacer()
            
            FullWidthButton(title: "Continue", onPress: onPress)
                .padding(.top)
        }
        .padding()
    }
}

struct ScrollerScreenReviewsView: View {
    
    let onPress: () -> Void
    
    var body: some View {
        VStack {
            
            Text("Trusted by \nThousands")
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding()
            
            Spacer()
            
            Image("app_reviews")
                .resizable()
                .aspectRatio(contentMode: .fill)
            
            Spacer()
            
            HStack {
                Spacer()
                Image("app_rating_banner")
                    .resizable()
                    .aspectRatio(contentMode: .fit)

                Spacer()
                Image("notes_created_banner")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                Spacer()
            }
            .frame(height: 80)
            
            FullWidthButton(title: "Continue", onPress: onPress)
                .padding(.top)
        }
        .padding()
    }
}
