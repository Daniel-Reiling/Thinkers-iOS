//
//  SubscriptionOptionView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct SubscriptionOptionButton: View {

    let timePeriod: String
    let price: String
    let discountedPrice: String?

    let selected: Bool
    let bannerText: String?
    let action: (() -> Void)

    var borderColor: Color {
        return selected ? Color.clear : Color.orange
    }

    var backgroundColor: Color {
        return selected ? Color.orange : Color(UIColor.secondarySystemBackground)
    }

    var body: some View {
        Button(action: {
            action()
        }, label: {
            VStack(spacing: 6) {

                ZStack {

                    backgroundColor
                        .cornerRadius(6)
                        .clipped()

                    VStack(alignment: .center, spacing: 4) {

                        Text(timePeriod)
                            .font(.headline)
                            .fontWeight(.bold)

                        Text(price)
                            .font(.headline)

                        if let standardPrice = discountedPrice {
                            Text(standardPrice)
                                .font(.footnote)
                                .strikethrough()
                        }
                    }
                    .foregroundColor(selected ? Color.white : Color.primary)
                }
                .frame(height: 100)

                if let banner = bannerText {
                    Text(banner)
                        .font(.footnote)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }

            }
        })
        .buttonStyle(PlainButtonStyle())
        .frame(maxWidth: .infinity)
    }
}
