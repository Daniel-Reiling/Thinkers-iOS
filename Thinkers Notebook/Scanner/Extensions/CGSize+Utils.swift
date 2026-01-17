//
//  CGSize+Utils.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/19/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

extension CGSize {
    func multiplied(by value: CGFloat) -> CGSize {
        CGSize(width: self.width * value, height: self.height * value)
    }
}
