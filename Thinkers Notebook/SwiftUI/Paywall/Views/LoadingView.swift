//
//  LoadingView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct LoadingView: View {

    let title: String
    let tintColor: Color

    init(title: String = "Loading...", tintColor: Color = .primary) {
        self.title = title
        self.tintColor = tintColor
    }

    var body: some View {
        ZStack {
            if #available(iOS 14.0, *) {
                ProgressView()
                    .accentColor(tintColor)
            } else {
                Text(title)
            }
        }
    }
}
