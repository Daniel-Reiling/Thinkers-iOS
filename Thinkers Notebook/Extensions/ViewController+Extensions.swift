//
//  ViewController+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 06/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UIViewController {
    
    public static var current: UIViewController? {
        if let controller = UIApplication.shared.keyWindow?.rootViewController {
            return findCurrent(controller)
        }
        return nil
    }

    private static func findCurrent(_ controller: UIViewController) -> UIViewController {
        if let controller = controller.presentedViewController {
            return findCurrent(controller)
        } else if let controller = controller as? UISplitViewController, let lastViewController = controller.viewControllers.first, controller.viewControllers.count > 0 {
            return findCurrent(lastViewController)
        } else if let controller = controller as? UINavigationController, let topViewController = controller.topViewController, controller.viewControllers.count > 0 {
            return findCurrent(topViewController)
        } else if let controller = controller as? UITabBarController, let selectedViewController = controller.selectedViewController, (controller.viewControllers?.count ?? 0) > 0 {
            return findCurrent(selectedViewController)
        } else {
            return controller
        }
    }
}

extension UIViewController {

    /// Returns view controller wrapped in dufault UINavigationController
    var withDefaultNavigationController: UINavigationController {
        UINavigationController(rootViewController: self)
    }

    /// Returns view controller wrapped in dufault UINavigationController
    var withLargeTitleNavigationController: UINavigationController {
        LargeTitleNavigaitonViewController(rootViewController: self)
    }

    /// Returns view controller wrapped in BaseNavigationController
    var withBaseNavigationController: BaseNavigationController {
        BaseNavigationController(rootViewController: self)
    }

    /// Returns view controller wrapped in TransparentNavigaitonController subclassed from BaseNavigaitonController
    var withTransparentNavigationBar: TransparentNavigationController {
        TransparentNavigationController(rootViewController: self)
    }
}
