//
//  UITextView+Placeholder.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/21/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

extension UITextView {

    func setPlaceholder(_ placeholder: String) {
        let placeholderLabel = UILabel()
        placeholderLabel.text = placeholder
        placeholderLabel.font = self.font
        placeholderLabel.sizeToFit()
        placeholderLabel.tag = 222
        placeholderLabel.frame.origin = CGPoint(x: 5, y: (self.font?.pointSize)! / 2)
        placeholderLabel.textColor = .placeholderText
        placeholderLabel.isHidden = !self.text.isEmpty
        self.addSubview(placeholderLabel)
    }

    func checkPlaceholder() {
        guard let placeholderLabel = self.viewWithTag(222) as? UILabel else { return }
        placeholderLabel.isHidden = !self.text.isEmpty
    }
}
