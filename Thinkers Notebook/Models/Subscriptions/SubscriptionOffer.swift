//
//  SubscriptionOffer.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct SubscriptionOffer: Identifiable {
    
    var id: String
    var offeringID: String
    var priceString: String
    var introPriceString: String
    var length: SubscriptionLength

    var displayTitle: String {
        return "\(priceString) / \(length.title)"
    }
}
