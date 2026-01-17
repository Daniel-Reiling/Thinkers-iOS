//
//  StartSubscriptionButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct StartSubscriptionButton: View {

    let buttonTitle: String
    let currentOffer: SubscriptionOffer?
    let isPurchasing: Bool
    let buttonAction: (() -> Void)

    var body: some View {
        VStack {
            Button(action: {
                buttonAction()
            }, label: {
                ZStack {

                    Color.orange

                    if isPurchasing {
                        LoadingView(title: "Purchasing...", tintColor: .white)
                    } else {
                        Text(buttonTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                }
                .cornerRadius(6)
                .frame(maxWidth: .infinity, minHeight: 50, maxHeight: 50)
                .clipped()
            })
            .buttonStyle(PlainButtonStyle())

            if let offer = currentOffer {
                Text("7 Day Free Trial - Then \(offer.priceString) / \(offer.length.title)")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
}
