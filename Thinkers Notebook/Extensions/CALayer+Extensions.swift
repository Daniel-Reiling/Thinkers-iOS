//
//  CALayer+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 09/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

// swiftlint:disable identifier_name
extension CALayer {
    func applySketchShadow(
        color: UIColor = .black,
        alpha: Float = 0.25,
        x: CGFloat = 0,
        y: CGFloat = 1,
        blur: CGFloat = 3,
        spread: CGFloat = 0) {
        
        shadowColor = color.cgColor
        shadowOpacity = alpha
        shadowOffset = CGSize(width: x, height: y)
        shadowRadius = blur / 2.0
        if spread == 0 {
            shadowPath = nil
        } else {
            let dx = -spread
            let rect = bounds.insetBy(dx: dx, dy: dx)
            shadowPath = UIBezierPath(rect: rect).cgPath
        }
    }
}
// swiftlint:enable identifier_name
