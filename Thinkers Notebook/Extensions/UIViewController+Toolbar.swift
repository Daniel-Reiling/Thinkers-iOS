//
//  UIViewController+Toolbar.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 12/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UIViewController {
    
    @discardableResult
    func setToolbarItems(_ items: [UIBarButtonItem],
                         toNavigationVC: Bool = false) -> UIToolbar {
        
        if let navigationVC = navigationController, toNavigationVC {
            toolbarItems = items
            return navigationVC.toolbar
        } else {
            let toolbar = UIToolbar()
            toolbar.tintColor = Asset.thinkersPrimary.color
            toolbar.items = items
            view.addSubview(toolbar)
            toolbar.addConstraint(fromLeft: 0.0, toRight: 0.0)
            toolbar.addConstraintFromBottomSafeArea()
            
            return toolbar
        }
    }
}
