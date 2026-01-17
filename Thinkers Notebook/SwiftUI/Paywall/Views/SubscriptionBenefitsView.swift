//
//  SubscriptionBenefitsView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/12/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct SubscriptionBenefit {
    var title: String
    var description: String
    var systemImageName: String
}

struct SubscriptionBenefitsView: View {

    let benefits = [
        SubscriptionBenefit(title: "Simple Sharing",
                            description: "Share with anyone on any device",
                            systemImageName: "person.2.square.stack.fill"),
        SubscriptionBenefit(title: "Convenient collaboration",
                            description: "Get comments when you share",
                            systemImageName: "person.3.fill"),
        SubscriptionBenefit(title: "Handwriting recognition",
                            description: "Handwriting to searchable text",
                            systemImageName: "square.and.pencil"),
        SubscriptionBenefit(title: "Voice transcription",
                            description: "Audio/video to searchable text",
                            systemImageName: "mic.fill"),
        SubscriptionBenefit(title: "Smart search",
                            description: "Retrieve notes instantly & intuitively.",
                            systemImageName: "magnifyingglass.circle.fill"),
        SubscriptionBenefit(title: "Easy tag management",
                            description: "Add, delete, edit tags with ease",
                            systemImageName: "tag.fill"),
        SubscriptionBenefit(title: "Location awareness",
                            description: "Opt in for location-aware notes",
                            systemImageName: "location.fill.viewfinder"),
        SubscriptionBenefit(title: "Personalized organization",
                            description: "Customize your folders and layout",
                            systemImageName: "folder.fill"),
        SubscriptionBenefit(title: "Automatic backup & storage",
                            description: "Safety and security you can trust.",
                            systemImageName: "externaldrive.badge.timemachine"),
        SubscriptionBenefit(title: "Optional cloud sync",
                            description: "Sync with your preferred provider.",
                            systemImageName: "checkmark.icloud.fill"),
        SubscriptionBenefit(title: "Track comments and updates",
                            description: "Track comments and important updates.",
                            systemImageName: "bubble.left.and.bubble.right.fill")
    ]

    var body: some View {
        VStack(spacing: 14) {

            Text("Additional Features")
                .font(.title)
                .fontWeight(.bold)

            ForEach(0..<benefits.count) { index in
                SubscriptionBenefitView(benefit: benefits[index])
            }
        }
    }
}

struct SubscriptionBenefitView: View {

    var benefit: SubscriptionBenefit

    var body: some View {
        HStack {

            Image(systemName: benefit.systemImageName)
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .foregroundColor(.secondary)
                .frame(width: 40, height: 40)
                .padding()

            VStack(alignment: .leading, spacing: 4) {

                Text(benefit.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(benefit.description)
                    .font(.subheadline)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
    }
}
