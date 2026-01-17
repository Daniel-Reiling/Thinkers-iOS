//
//  UIAlertAction+Extensions.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

extension UIAlertAction {
    
    func addStyle() {
        setValue(UIColor.tertiaryLabel, forKey: "titleTextColor")
    }
}
