//
//  HintController.swift
//  Scanner
//
//  Created by Daniel Reiling on 1/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

class HintController {
    
    enum Constants {
        static let displayInterval = 2.0
    }

    // MARK: - Public Properties
    weak var hintLabel: UILabel?

    // MARK: - Private Properties
    private var hideLabelTimer: Timer?

    // MARK: - Initializers
    init(hintLabel: UILabel) {
        self.hintLabel = hintLabel
        self.hintLabel?.layer.cornerRadius = 5.0
        self.hintLabel?.clipsToBounds = true
    }

    // MARK: - Public Methods
    func show(hint: String, isOn: Bool = false) {
        guard let label = hintLabel else { return }
        label.text = hint
        label.font = UIFont.preferredFont(for: .body, weight: .regular)

        if isOn {
            label.backgroundColor = UIColor.primaryColor
            label.textColor = .black
        } else {
            label.backgroundColor = UIColor.black.withAlphaComponent(0.5)
            label.textColor = .white
        }

        showHint()
    }

    // MARK: - Private Methods
    private func showHint() {
        hideLabelTimer?.invalidate()
        hideLabelTimer = nil

        hintLabel?.layer.opacity = 0
        hintLabel?.isHidden = false

        UIView.animate(withDuration: 0.2, animations: {
            self.hintLabel?.layer.opacity = 1.0
        }, completion: { _ in
            self.hintLabel?.layer.opacity = 1.0
            self.hideLabelTimer = Timer.scheduledTimer(withTimeInterval: Constants.displayInterval, repeats: false, block: { _ in
                self.hideHint()
            })
        })
    }

    private func hideHint() {
        UIView.animate(withDuration: 0.2, animations: {
            self.hintLabel?.layer.opacity = 0.0
        }, completion: { _ in
            self.hintLabel?.layer.opacity = 0.0
            self.hintLabel?.isHidden = true
            self.hideLabelTimer = nil
        })
    }
}
