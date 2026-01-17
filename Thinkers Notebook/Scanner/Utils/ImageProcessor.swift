//
//  ImageProcessor.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/10/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import CoreImage
import Foundation
import UIKit

class ImageProcessor {
    
    func process(image: UIImage, rect: TNRectangle?, orientation: TNScannerViewController.Orientation? = nil) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        guard let rect = rect else { return nil }

        let imageSize = ciImage.extent.size

        let topLeft = rect.topLeft.scaled(to: imageSize)
        let topRight = rect.topRight.scaled(to: imageSize)
        let bottomLeft = rect.bottomLeft.scaled(to: imageSize)
        let bottomRight = rect.bottomRight.scaled(to: imageSize)

        let perspectiveCorrection = CIFilter(name: "CIPerspectiveCorrection")!
        perspectiveCorrection.setValue(CIVector(cgPoint: topLeft), forKey: "inputTopLeft")
        perspectiveCorrection.setValue(CIVector(cgPoint: topRight), forKey: "inputTopRight")
        perspectiveCorrection.setValue(CIVector(cgPoint: bottomRight), forKey: "inputBottomRight")
        perspectiveCorrection.setValue(CIVector(cgPoint: bottomLeft), forKey: "inputBottomLeft")
        perspectiveCorrection.setValue(ciImage, forKey: kCIInputImageKey)

        guard let outputCiImage = perspectiveCorrection.outputImage else { return nil }

        // Correct orientation based on how the user is holding the phone
        let rotatedImage: UIImage?
        switch orientation {
        case .portrait: rotatedImage = UIImage(ciImage: outputCiImage).rotate(.counterClockwise, rotations: 1)
        case .left: rotatedImage = UIImage(ciImage: outputCiImage)
        case .right: rotatedImage = UIImage(ciImage: outputCiImage).rotate(.counterClockwise, rotations: 2)
        default: rotatedImage = UIImage(ciImage: outputCiImage).rotate(.counterClockwise, rotations: 1)
        }

        return rotatedImage
    }
}
