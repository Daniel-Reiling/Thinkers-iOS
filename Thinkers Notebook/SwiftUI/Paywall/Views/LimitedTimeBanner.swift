//
//  LimitedTimeBanner.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct LimitedTimeBanner: View {

    var offsetDate: Date?

    var body: some View {

        if let countdownDate = offsetDate, #available(iOS 14.0, *) {
            VStack(spacing: 4) {
                HStack {
                    Text("Limited Time Offer: ")
                        .fontWeight(.bold)

                    Text(countdownDate, style: .timer)
                        .fontWeight(.bold)
                }
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(6)
            .font(.title3)
            .padding(.top)

        } else {
            HStack {
                Text("Limited Time Offer!")
                    .fontWeight(.bold)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(6)
            .font(.headline)
            .padding(.top)
        }

    }
}
