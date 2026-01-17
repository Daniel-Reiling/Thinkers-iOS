//
//  SubscriptionOptions.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct SubscriptionOptions: View {

    let packages: [SubscriptionOffer]
    @Binding var selectedPackage: SubscriptionOffer?
    let annualDecoration: String = "Best Value!"

    var body: some View {

        HStack(alignment: .top) {
            ForEach(packages) { package in
                SubscriptionOptionButton(timePeriod: package.length.title,
                                         price: package.priceString,
                                         discountedPrice: nil,
                                         selected: selectedPackage?.id == package.id,
                                         bannerText: nil) {
                    selectedPackage = package
                }
            }
        }
    }
}

struct DiscountedSubscriptionOptions: View {

    let standardPackages: [SubscriptionOffer]
    let discountedPackages: [SubscriptionOffer]
    let annualDecoration: String?

    @Binding var selectedPackage: SubscriptionOffer?

    var offers: [SubscriptionOffer] {
        return discountedPackages.filter({ (standardPackageFor($0) != nil) })
    }

    var body: some View {
        HStack(alignment: .top) {
            ForEach(offers) { offer in
                SubscriptionOptionButton(timePeriod: offer.length.title,
                                         price: offer.priceString,
                                         discountedPrice: standardPackageFor(offer)?.priceString,
                                         selected: selectedPackage?.id == offer.id,
                                         bannerText: banner(for: offer)) {
                    selectedPackage = offer
                }
            }
        }
    }

    private func banner(for offer: SubscriptionOffer) -> String? {
        if let decoration = annualDecoration, offer.length == .oneYear {
            return decoration
        }
        return nil
    }

    private func standardPackageFor(_ discountedPackage: SubscriptionOffer) -> SubscriptionOffer? {
        return standardPackages.first(where: { $0.length == discountedPackage.length })
    }
}
