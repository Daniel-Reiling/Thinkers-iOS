//
//  PaywallLegalView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct PaywallLegalView: View {

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Spacer()
            if #available(iOS 14.0, *) {
                Link("Terms of Service", destination: URL(string: GlobalConstants.Links.termsOfService)!)
            } else {
                Text("Privacy Policy")
            }
            Text("|")
            if #available(iOS 14.0, *) {
                Link("Privacy Policy", destination: URL(string: GlobalConstants.Links.privacyPolicy)!)
            } else {
                Text("Privacy Policy")
            }
            Spacer()
        }
        .font(.footnote)
        .foregroundColor(.secondary)
    }
}
