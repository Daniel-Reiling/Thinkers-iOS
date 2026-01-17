//
//  ContinueButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/12/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct ContinueButton: View {

    let buttonTitle: String
    let buttonAction: (() -> Void)

    var body: some View {
        Button(action: {
            buttonAction()
        }, label: {
            ZStack {

                Color(UIColor.secondarySystemBackground)

                Text(buttonTitle)
                    .fontWeight(.bold)
            }
            .cornerRadius(6)
            .frame(maxWidth: .infinity, minHeight: 50, maxHeight: 50)
            .clipped()
        })
        .buttonStyle(PlainButtonStyle())
    }
}
