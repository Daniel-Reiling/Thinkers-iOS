//
//  BlurredBackgroundButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class BlurredBackgroundButton: InsetsAwareButton {

    // MARK: - Private Properties
    private let blurredBackgroundView: UIView = {
        let blurEffect = UIBlurEffect(style: .regular)
        let view = UIVisualEffectView(effect: blurEffect)
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - UIButton
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        blurredBackgroundView.frame = bounds
        if let imageView = self.imageView {
            imageView.backgroundColor = .clear
            self.bringSubviewToFront(imageView)
        }
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .clear
        clipsToBounds = true
        addSubview(blurredBackgroundView)
        blurredBackgroundView.frame = bounds
    }
}
