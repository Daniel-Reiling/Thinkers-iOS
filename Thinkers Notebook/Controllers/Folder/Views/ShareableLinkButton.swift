//
//  ShareableLinkButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

final class ShareableLinkButton: InsetsAwareButton {

    // MARK: - UI
    let backgroundBlur: UIView = {
        let blur = UIBlurEffect(style: .regular)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.isUserInteractionEnabled = false
        return blurView
    }()

    // MARK: - Initializers
    convenience init() {
        self.init(type: .system)
        setupUI()
    }

    // MARK: - UIButton
    override func layoutSubviews() {
        super.layoutSubviews()

        backgroundBlur.frame = bounds
        layer.cornerRadius = backgroundBlur.bounds.size.height / 2
    }

    // MARK: - Public Methods
    func setBlurred(_ isBlurred: Bool) {

        backgroundBlur.removeFromSuperview()
        backgroundColor = nil

        if isBlurred {
            backgroundBlur.removeFromSuperview()
            insertSubview(backgroundBlur, at: 0)
        } else {
            backgroundColor = .systemGray
        }
    }

    // MARK: - Private Methods
    private func setupUI() {
        clipsToBounds = true
        insertSubview(backgroundBlur, at: 0)
    }
}
