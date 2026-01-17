//
//  SkyFloatingLabelTextField+EmailLoginStyle.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 1/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import SkyFloatingLabelTextField
import UIKit

extension SkyFloatingLabelTextField {
  func setupForEmailLogin() {
    tintColor = UIColor.primaryColor
    textColor = UIColor.black

    selectedTitleColor = .primaryColor
    selectedLineColor = .primaryColor

    lineHeight = 1.0
    selectedLineHeight = 2.0

    clearButtonMode = UITextField.ViewMode.whileEditing
  }
}
