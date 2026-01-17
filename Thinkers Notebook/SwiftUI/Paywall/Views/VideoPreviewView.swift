//
//  VideoPreviewView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct VideoPreviewView: View {

    let action: (() -> Void)
    
    var body: some View {

        if #available(iOS 14.0, *) {

        } else {
            Image("guide_cover")
                .resizable()
                .aspectRatio(contentMode: .fit)
        }

        ZStack {
            Image("guide_header")
                .resizable()
                .aspectRatio(contentMode: .fill)

            Color.black.opacity(0.5)

            Image(systemName: "play.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
        }
        .frame(height: 240)
        .clipped()
        .onTapGesture {
            action()
        }
    }
}
