//
//  RectangleResult.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/8/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

/// Data model for passing data about rectangles detected
struct TNRectangle {
    let topLeft: CGPoint
    let topRight: CGPoint
    let bottomLeft: CGPoint
    let bottomRight: CGPoint
    let boundingBox: CGRect
}
