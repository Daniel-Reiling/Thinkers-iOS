//
//  SubscriptionLength.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

enum SubscriptionLength {

    case oneMonth
    case sixMonth
    case oneYear

    var title: String {
        switch self {
        case .oneMonth: return "Monthly"
        case .sixMonth: return "6 Months"
        case .oneYear: return "Yearly"
        }
    }
}
