//
//  UITabBarController+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 07/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UITabBarController {
    func setTabBar(hidden: Bool, completion: ((Bool) -> Void)? = nil) {
        guard isTabBarHidden != hidden else { return }
        let tabBarHeight = tabBar.frame.height + 24
        let offsetY = hidden ? tabBarHeight : -tabBarHeight
        let endFrame = tabBar.frame.offsetBy(dx: 0, dy: offsetY)
        let cvc = viewControllers?[selectedIndex]
        var newInsets = cvc?.additionalSafeAreaInsets
        
        weak var tabBarRef = self.tabBar
        UIView.animate(withDuration: 0.1, animations: {
            
        }, completion: { isFinished in
            let height: CGFloat = offsetY + (UIApplication.shared.keyWindow?.safeAreaInsets.bottom ?? 0)
            newInsets?.bottom -= height
            cvc?.additionalSafeAreaInsets = newInsets!
            if isFinished {
                UIView.animate(withDuration: 0.2, animations: {
                    tabBarRef?.frame = endFrame
                }, completion: completion)
            }
        })
    }
    
    var isTabBarHidden: Bool {
        return !tabBar.frame.intersects(view.frame)
    }
}
