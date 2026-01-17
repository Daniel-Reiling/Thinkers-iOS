//
//  AlertController+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 05/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UIAlertController {
    
    @discardableResult
    func addAction(title: String?, style: UIAlertAction.Style = .default, handler: ((UIAlertAction) -> Void)? = nil) -> Self {
        addAction(UIAlertAction(title: title, style: style, handler: handler))
        return self
    }

    func actionSheet(title: String? = nil, message: String? = nil) -> UIAlertController {
        UIAlertController(title: title, message: message, preferredStyle: .actionSheet)
    }

    static func alert(title: String? = nil, message: String? = nil) -> UIAlertController {
        UIAlertController(title: title, message: message, preferredStyle: .alert)
    }

    func present(in controller: UIViewController? = .current, animated: Bool = true, completion: (() -> Void)? = nil) {
        controller?.present(self, animated: animated, completion: completion)
    }

    func addActions(actions: [UIAlertAction]) {
        actions.forEach { addAction($0) }
    }
}
