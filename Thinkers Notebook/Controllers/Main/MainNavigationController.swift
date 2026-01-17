//
//  MainNavigationController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class MainNavigationController: BaseNavigationController {

    // MARK: - Initializers
    override init(rootViewController: UIViewController) {
        super.init(rootViewController: rootViewController)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UINavigationController
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavbar()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationBar.tintColor = .primaryColor
        navigationBar.isTranslucent = true
    }
}
