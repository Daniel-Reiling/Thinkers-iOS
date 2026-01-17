//
//  ScannerSaveButton.swift
//  Scanner
//
//  Created by Daniel Reiling on 1/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ScannerSaveButton: UIButton {
    // MARK: - UIButton
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.size.height / 2.0
    }

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        backgroundColor = .white
        setTitleColor(.black, for: .normal)
        titleLabel?.font = .systemFont(ofSize: 15.0, weight: .semibold)
        layer.cornerRadius = bounds.size.height / 2.0
        clipsToBounds = true
    }
}
