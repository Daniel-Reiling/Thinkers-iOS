//
//  CGRect+Utils.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/9/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import CoreGraphics
import Foundation

extension CGRect {
    func scaled(to size: CGSize) -> CGRect {
        CGRect(
            x: self.origin.x * size.width,
            y: self.origin.y * size.height,
            width: self.size.width * size.width,
            height: self.size.height * size.height
        )
    }
}
