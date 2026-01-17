//
//  UISearchbar+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 05/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UISearchBar {
    convenience init(frame: CGRect, translucent: Bool) {
        self.init(frame: frame)
        if translucent {
            isTranslucent = true
            searchBarStyle = .minimal
            backgroundImage = UIImage.fromColor(color: UIColor.clear)
            scopeBarBackgroundImage = UIImage.fromColor(color: UIColor.clear)
        }
    }
}
