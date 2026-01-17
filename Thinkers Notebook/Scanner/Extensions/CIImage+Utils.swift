//
//  CoreImage+Utils.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/16/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import CoreImage
import Foundation
import UIKit

extension CIImage {
    func getUIImage() -> UIImage {
        let context = CIContext(options: nil)
        let cgImage: CGImage = context.createCGImage(self, from: extent)!
        let image = UIImage(cgImage: cgImage)
        return image
    }
}
