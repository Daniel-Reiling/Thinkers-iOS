//
//  CGPoint+Utils.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/9/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import CoreGraphics
import Foundation

extension CGPoint {
    
    func scaled(to size: CGSize) -> CGPoint {
        CGPoint(x: self.x * size.width, y: self.y * size.height)
    }

    func scaled(to toSize: CGSize, from fromSize: CGSize) -> CGPoint {
        let newX = (self.x * fromSize.width) / (fromSize.width * toSize.height)
        let newY = (self.y * fromSize.height) / (fromSize.height * toSize.height)
        return CGPoint(x: newX, y: newY)
    }

    func multiplied(by value: CGFloat) -> CGPoint {
        CGPoint(x: self.x * value, y: self.y * value)
    }

    func flipped() -> CGPoint {
        let pointX = self.x
        let pointY = self.y
        return CGPoint(x: pointY, y: pointX)
    }
}
