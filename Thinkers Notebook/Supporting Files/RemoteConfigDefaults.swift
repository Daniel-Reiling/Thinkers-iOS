//
//  RemoteConfigDefaults.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct RemoteConfigDefaults {

    struct Keys {
        static let paywallPurchaseButtonTitle = "paywall_purchase_button_title"
        static let paywallContinueButtonTitle = "paywall_continue_button_title"
        static let paywallAnnualButtonDecoration = "paywall_annual_button_decoration"
    }

    static let defaultValues: [String: NSObject] = [
        Keys.paywallPurchaseButtonTitle: "Start Free Trial" as NSObject,
        Keys.paywallContinueButtonTitle: "Continue with Limited Access" as NSObject,
        Keys.paywallAnnualButtonDecoration: "Best Value!" as NSObject
    ]
}
