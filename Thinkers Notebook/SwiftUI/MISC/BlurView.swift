//
//  BlurView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/20/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct BlurView: UIViewRepresentable {
    
    func makeUIView(context: Context) -> UIVisualEffectView {
        let blur = UIBlurEffect(style: .regular)
        let blurView = UIVisualEffectView(effect: blur)
        return blurView
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        
    }
}
