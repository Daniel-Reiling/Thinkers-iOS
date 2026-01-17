//
//  PlaceholderTextView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/10/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class PlaceholderTextView: UITextView {

    // MARK: - Public Properties
    var placeholder: String?

    // MARK: - Private Properties
    lazy var placeholderLabel: UILabel = {
      let label = UILabel()
      label.textColor = UIColor(white: 0.5, alpha: 0.85)
      label.backgroundColor = .clear
      return label
    }()
}

extension PlaceholderTextView: UITextViewDelegate {
    
}
