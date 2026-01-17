//
//  UIImage+Rotation.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 11/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UIImage {

    enum RotationDirection {
        case clockwise
        case counterClockwise
    }

    func rotate(_ direction: RotationDirection, rotations: Int) -> UIImage? {
        let radians: Float = (Float.pi / 2) * Float(rotations) * (direction == .clockwise ? -1 : 1)
        return rotate(radians: radians)
    }

    func rotate(radians: Float) -> UIImage? {

        var newSize = CGRect(origin: CGPoint.zero, size: self.size).applying(CGAffineTransform(rotationAngle: CGFloat(radians))).size
        
        // Trim off the extremely small float value to prevent core graphics from rounding it up
        newSize.width = floor(newSize.width)
        newSize.height = floor(newSize.height)

        UIGraphicsBeginImageContextWithOptions(newSize, false, self.scale)
        let context = UIGraphicsGetCurrentContext()!

        // Move origin to middle
        context.translateBy(x: newSize.width / 2, y: newSize.height / 2)
        // Rotate around middle
        context.rotate(by: CGFloat(radians))
        // Draw the image at its center
        self.draw(in: CGRect(x: -self.size.width / 2, y: -self.size.height / 2, width: self.size.width, height: self.size.height))

        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return newImage
    }

}
