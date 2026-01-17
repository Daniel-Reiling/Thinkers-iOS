//
//  FullWidthButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/16/24.
//  Copyright © 2024 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit

struct FullWidthButton: View {
    
    let title: String
    let onPress: () -> Void
    
    func onAction() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        onPress()
    }
    
    var body: some View {
        Button(action: onAction) {
            HStack {
                Spacer()
                Text(title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Spacer()
            }
            .frame(height: 60)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color("full_width_button_top"),
                        Color("full_width_button_bottom")
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
