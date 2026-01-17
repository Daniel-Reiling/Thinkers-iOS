//
//  UIView+Fade.swift
//  Scanner
//
//  Created by Daniel Reiling on 1/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

extension UIView {
    func fadeIn(_ duration: TimeInterval = 0.1, delay: TimeInterval = 0.0, completion: @escaping ((Bool) -> Void) = { (finished: Bool) -> Void in }) {
        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.alpha = 1.0
        }, completion: completion)  }

    func fadeOut(_ duration: TimeInterval = 0.3, delay: TimeInterval = 0.0, completion: @escaping (Bool) -> Void = { (finished: Bool) -> Void in }) {
        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.alpha = 0.0
        }, completion: completion)
    }

    func animate(_ duration: TimeInterval = 1.0, delay: TimeInterval = 0.0, animations: @escaping () -> Void, completion: (() -> Void)?) {
        UIView.animate(withDuration: duration, delay: delay, animations: animations, completion: { _ in
            completion?()
        })
    }
}
