//
//  AddFolderViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FolderEditNavigationController: UINavigationController {

    // MARK: - Initializers
    init() {
        super.init(nibName: nil, bundle: nil)

        let 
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
        navigationBar.scrollEdgeAppearance = navigationBar.standardAppearance
    }
}
