//
//  GradientButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class GradientButton: UIButton {

    // MARK: - UI
    lazy var gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        return layer
    }()

    // MARK: - UIButton
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        applyDefaultGradient()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = layer.bounds
    }

    // MARK: - Private Methods
    private func setupUI() {
        layer.cornerRadius = 8.0
        clipsToBounds = true
        layer.addSublayer(gradientLayer)
    }

    private func applyDefaultGradient() {
        gradientLayer.colors = [
            Asset.gradientButtonStart.color.cgColor,
            Asset.gradientButtonEnd.color.cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.4, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.9, y: 1)
    }
}
