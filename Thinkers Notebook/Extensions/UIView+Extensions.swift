//
//  UIView+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 07/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UIView {
    func shake() {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
        animation.duration = 1
        animation.values = [-20.0, 20.0, -20.0, 20.0, -10.0, 10.0, -5.0, 5.0, 0.0 ]
        layer.add(animation, forKey: "shake")
    }
}

extension UIView {
    func animateLayoutIfNeededWithBounce(_ bounce: Bool, options: UIView.AnimationOptions, animations: (() -> Void)?) {
        let duration = bounce ? 0.5 : 0.2
        self.animateLayoutIfNeededWithDuration(duration, bounce: bounce, options: options, animations: animations)
    }
    
    func animateLayoutIfNeededWithDuration(_ duration: TimeInterval, bounce: Bool, options: UIView.AnimationOptions, animations:(() -> Void)?) {
        if bounce {
            UIView.animate(withDuration: duration, delay: 0.0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.7, options: options, animations: { () -> Void in
                self.layoutIfNeeded()
                if let animations = animations {
                    animations()
                }
            }, completion: nil)
        } else {
            UIView.animate(withDuration: duration, delay: 0.0, options: options, animations: { () -> Void in
                self.layoutIfNeeded()
                if let animations = animations {
                    animations()
                }
            }, completion: nil)
        }
    }
}

extension UIView {
    func roundCorners(_ corners: UIRectCorner, radius: CGFloat) {
        if #available(iOS 11.0, *) {
            clipsToBounds = true
            layer.cornerRadius = radius
            layer.maskedCorners = CACornerMask(rawValue: corners.rawValue)
        } else {
            let path = UIBezierPath(roundedRect: bounds, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
            let mask = CAShapeLayer()
            mask.path = path.cgPath
            layer.mask = mask
        }
    }
}

extension UIView {
    func setHiddenAnimated(hidden: Bool, stackView: UIStackView) {
        hidden ? hideAnimated(in: stackView) : showAnimated(in: stackView)
    }
    
    func hideAnimated(in stackView: UIStackView) {
        if !isHidden {
            UIView.animate(
                withDuration: 0.35,
                delay: 0,
                usingSpringWithDamping: 0.9,
                initialSpringVelocity: 1,
                options: [],
                animations: {
                    self.isHidden = true
                    stackView.layoutIfNeeded()
                },
                completion: nil
            )
        }
    }
    
    func showAnimated(in stackView: UIStackView) {
        if isHidden {
            UIView.animate(
                withDuration: 0.35,
                delay: 0,
                usingSpringWithDamping: 0.9,
                initialSpringVelocity: 1,
                options: [],
                animations: {
                    self.isHidden = false
                    stackView.layoutIfNeeded()
                },
                completion: nil
            )
        }
    }
}
