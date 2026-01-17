//
//  ScanReviewNavigationController.swift
//  Scanner
//
//  Created by Daniel Reiling on 1/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ScanReviewNavigationController: UINavigationController {
    
    // MARK: - UINavigationController
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavbar()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationBar.isTranslucent = true
        navigationBar.backgroundColor = .black
        navigationBar.tintColor = .white
        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.shadowImage = UIImage()

        navigationBar.titleTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.white
        ]
    }
}
