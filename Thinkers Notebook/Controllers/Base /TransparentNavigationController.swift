//
//  TransparentNavigationController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 10/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class TransparentNavigationController: BaseNavigationController {

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationBar.setBackgroundImage(UIImage(), for: .default)
        navigationBar.shadowImage = UIImage()
        navigationBar.isTranslucent = true
        navigationBar.tintColor = .primaryColor
        view.backgroundColor = .clear
    }
}
