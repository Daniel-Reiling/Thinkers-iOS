//
//  SubscribeLoadingButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class SubscribeLoadingButton: UIButton {
    
    var originalButtonText: String?
    var activityIndicator: UIActivityIndicatorView!

    func showLoading(color: UIColor = .white) {
        originalButtonText = self.titleLabel?.text
        self.setTitle("", for: .normal)

        if activityIndicator == nil {
            activityIndicator = createActivityIndicator(color: color)
        }

        showSpinning()
    }

    func hideLoading() {
        if let indicator = activityIndicator {
            self.setTitle(originalButtonText, for: .normal)
            indicator.stopAnimating()
            indicator.isHidden = true
            indicator.removeFromSuperview()
            activityIndicator = nil
        }
    }

    private func createActivityIndicator(color: UIColor) -> UIActivityIndicatorView {
        let activityIndicator = UIActivityIndicatorView()
        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = color
        return activityIndicator
    }

    private func showSpinning() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(activityIndicator)
        centerActivityIndicatorInButton()
        activityIndicator.startAnimating()
    }

    private func centerActivityIndicatorInButton() {
        let xCenterConstraint = NSLayoutConstraint(item: self, attribute: .centerX, relatedBy: .equal, toItem: activityIndicator, attribute: .centerX, multiplier: 1, constant: 0)
        self.addConstraint(xCenterConstraint)

        let yCenterConstraint = NSLayoutConstraint(item: self, attribute: .centerY, relatedBy: .equal, toItem: activityIndicator, attribute: .centerY, multiplier: 1, constant: 0)
        self.addConstraint(yCenterConstraint)
    }
}
