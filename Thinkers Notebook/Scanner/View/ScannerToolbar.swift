//
//  ScannerToolbar.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/17/19.	
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ScannerToolbar: UIToolbar {
    // MARK: - UIToolbar
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    // MARK: - Private Methods
    private func setupUI() {
        setBackgroundImage(UIImage(), forToolbarPosition: .any, barMetrics: .default)
        setShadowImage(UIImage(), forToolbarPosition: .any)
        tintColor = .white
    }
}
