//
//  LargeTitleNavigaitonViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class LargeTitleNavigaitonViewController: UINavigationController {

    // MARK: - Initializers
    override init(rootViewController: UIViewController) {
        super.init(rootViewController: rootViewController)
        navigationBar.prefersLargeTitles = true
        navigationBar.tintColor = .systemOrange
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
