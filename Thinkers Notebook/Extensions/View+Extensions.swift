//
//  View+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 01/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

public extension CGFloat {
    var float: Float { Float(self) }
}

public extension Float {
    var cgFloat: CGFloat { CGFloat(self) }

    func toInt() -> Int? {
        if self > Float(Int.min) && self < Float(Int.max) {
            return Int(self)
        } else {
            return nil
        }
    }
}

#if os(iOS)
public typealias OldView = UIView
#elseif os(OSX)
import AppKit
public typealias View = NSView
public typealias UIEdgeInsets = NSEdgeInsets
#endif

public extension OldView {

    @discardableResult
    func addConstraintFill() -> [NSLayoutConstraint] {
        self.addConstraintsFillWithInsets(UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0))
    }

    @discardableResult
    func addConstraintsFillWithInsets(_ insets: UIEdgeInsets, priority: UILayoutPriority = .required) -> [NSLayoutConstraint] {
        let constraints1 = self.addConstraintFromTop(insets.top.float, toBottom: insets.bottom.float, priority: priority)!
        let constraints2 = self.addConstraint(fromLeft: insets.left.float, toRight: insets.right.float, priority: priority)!
        let constraints = [constraints1[0], // top
            constraints2[0], // left
            constraints1[1], // bottom
            constraints2[1]] // right
        return constraints
    }

    @discardableResult
    func addConstraintFromTop(_ top: Float, toBottom: Float, priority: UILayoutPriority = .required) -> [NSLayoutConstraint]? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraints = NSLayoutConstraint.constraints(withVisualFormat: "V:|-top-[self]-bottom-|", options: NSLayoutConstraint.FormatOptions(), metrics: ["top": top, "bottom": toBottom], views: ["self": self])
            constraints.forEach { $0.priority = priority }
            superview.addConstraints(constraints)
            return constraints
        }
        return nil
    }

    @discardableResult
    func addConstraint(fromLeft left: Float, toRight: Float, priority: UILayoutPriority = .required) -> [NSLayoutConstraint]? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraints = NSLayoutConstraint.constraints(withVisualFormat: "H:|-left-[self]-right-|",
                                                             options: NSLayoutConstraint.FormatOptions(),
                                                             metrics: ["left": left, "right": toRight],
                                                             views: ["self": self])
            constraints.forEach { $0.priority = priority }
            superview.addConstraints(constraints)
            return constraints
        }
        return nil
    }

    @discardableResult
    func addConstraintWithVisualFormat(_ format: String, distance: Float) -> NSLayoutConstraint? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraints = NSLayoutConstraint.constraints(withVisualFormat: format, options: NSLayoutConstraint.FormatOptions(), metrics: ["distance": distance], views: ["self": self])
            superview.addConstraints(constraints)
            if constraints.count != 1 { return nil }
            return constraints.first
        }
        return nil
    }

    @discardableResult
    func addConstraintFromTop(_ distance: Float) -> NSLayoutConstraint? {
        self.addConstraintWithVisualFormat("V:|-(distance)-[self]", distance: distance)
    }

    @discardableResult
    func addConstraintLessOrEqualFromTop(_ distance: Float) -> NSLayoutConstraint? {
        self.addConstraintWithVisualFormat("V:|-(<=distance)-[self]", distance: distance)
    }

    @discardableResult
    func addConstraintFromBottom(_ distance: Float) -> NSLayoutConstraint? {
        self.addConstraintWithVisualFormat("V:[self]-(distance)-|", distance: distance)
    }

    @discardableResult
    func addConstraintFromBottomMargin(_ distance: Float, extraOffset: CGFloat = 0, moveWithKeyboard: Bool) -> NSLayoutConstraint? {
        addConstraintFromBottom(distance, extraOffset: extraOffset,
                                moveWithKeyboard: moveWithKeyboard, attribute: .bottomMargin)
    }

    @discardableResult
    func addConstraintFromBottom(_ distance: Float, extraOffset: CGFloat = 0, moveWithKeyboard: Bool) -> NSLayoutConstraint? {
        addConstraintFromBottom(distance, extraOffset: extraOffset,
                                moveWithKeyboard: moveWithKeyboard, attribute: .bottom)
    }

    private func addConstraintFromBottom(_ distance: Float, extraOffset: CGFloat = 0, moveWithKeyboard: Bool, attribute: NSLayoutConstraint.Attribute) -> NSLayoutConstraint? {
        if let superview = self.superview {
            if moveWithKeyboard {
                let constraint = KeyboardLayoutConstraint(item: self, attribute: .bottom, relatedBy: .equal, toItem: superview, attribute: attribute, multiplier: 1, constant: -distance.cgFloat)
                constraint.offset = -distance.cgFloat
                constraint.extraOffset = extraOffset
                superview.addConstraint(constraint)
                return constraint
            }

            return self.addConstraintFromBottom(distance)
        }

        return nil
    }
    
    @discardableResult
    func addConstraintFromLeft(_ left: Float, toRight: Float) -> [NSLayoutConstraint]? {
        if let superview = self.superview {
            translatesAutoresizingMaskIntoConstraints = false
            let constraints = NSLayoutConstraint.constraints(
                withVisualFormat: "H:|-left-[self]-right-|",
                options: NSLayoutConstraint.FormatOptions(),
                metrics: ["right": toRight, "left": left],
                views: ["self": self]
            )
            superview.addConstraints(constraints)
            return constraints
        }
        return nil
    }

    @discardableResult
    func addConstraintFromLeft(_ distance: Float) -> NSLayoutConstraint? {
        self.addConstraintWithVisualFormat("H:|-(distance)-[self]", distance: distance)
    }

    @discardableResult
    func addConstraintFromRight(_ distance: Float) -> NSLayoutConstraint? {
        self.addConstraintWithVisualFormat("H:[self]-(distance)-|", distance: distance)
    }

    @discardableResult
    func addConstraint(_ size: CGSize) -> [NSLayoutConstraint?] {
        [addConstraintWidth(size.width.float), addConstraintHeight(size.height.float)]
    }

    @discardableResult
    func addConstraintWidth(_ width: Float) -> NSLayoutConstraint? {
        self.translatesAutoresizingMaskIntoConstraints = false
        let constraint = NSLayoutConstraint(item: self, attribute: .width, relatedBy: .equal, toItem: nil, attribute: NSLayoutConstraint.Attribute.notAnAttribute, multiplier: 1.0, constant: width.cgFloat)
        self.addConstraint(constraint)
        return constraint
    }

    @discardableResult
    func addConstraintHeight(_ height: Float) -> NSLayoutConstraint? {
        self.translatesAutoresizingMaskIntoConstraints = false
        let constraint = NSLayoutConstraint(item: self, attribute: .height, relatedBy: .equal, toItem: nil, attribute: NSLayoutConstraint.Attribute.notAnAttribute, multiplier: 1.0, constant: height.cgFloat)
        self.addConstraint(constraint)
        return constraint
    }

    @discardableResult
    func addConstraintHeightLessOrEuqal(_ height: Float) -> NSLayoutConstraint? {
        self.translatesAutoresizingMaskIntoConstraints = false
        let constraint = NSLayoutConstraint(item: self, attribute: .height, relatedBy: .lessThanOrEqual, toItem: nil, attribute: NSLayoutConstraint.Attribute.notAnAttribute, multiplier: 1.0, constant: height.cgFloat)
        self.addConstraint(constraint)
        return constraint
    }

    @discardableResult
    func addConstraintHeightGreaterOrEuqal(_ height: Float) -> NSLayoutConstraint? {
        self.translatesAutoresizingMaskIntoConstraints = false
        let constraint = NSLayoutConstraint(item: self, attribute: .height, relatedBy: .greaterThanOrEqual, toItem: nil, attribute: NSLayoutConstraint.Attribute.notAnAttribute, multiplier: 1.0, constant: height.cgFloat)
        self.addConstraint(constraint)
        return constraint
    }

    @discardableResult
    func addConstraintWidthGreaterOrEqual(_ width: Float) -> NSLayoutConstraint? {
        self.translatesAutoresizingMaskIntoConstraints = false
        let constraint = NSLayoutConstraint(item: self, attribute: .width, relatedBy: .greaterThanOrEqual, toItem: nil, attribute: NSLayoutConstraint.Attribute.notAnAttribute, multiplier: 1.0, constant: width.cgFloat)
        self.addConstraint(constraint)
        return constraint
    }

    @discardableResult
    func addConstraintWidthLessOrEqual(_ width: Float) -> NSLayoutConstraint? {
        self.translatesAutoresizingMaskIntoConstraints = false
        let constraint = NSLayoutConstraint(item: self, attribute: .width, relatedBy: .lessThanOrEqual, toItem: nil, attribute: NSLayoutConstraint.Attribute.notAnAttribute, multiplier: 1.0, constant: width.cgFloat)
        self.addConstraint(constraint)
        return constraint
    }

    @discardableResult
    func addConstraintWidth(_ width: Float, height: Float) -> [NSLayoutConstraint]? {
        let constraint1 = self.addConstraintWidth(width)
        let constraint2 = self.addConstraintHeight(height)
        if let constraint1 = constraint1, let constraint2 = constraint2 {
            return [constraint1, constraint2]
        }
        return nil
    }

    @discardableResult
    func addConstraintCenteringX() -> NSLayoutConstraint? {
        self.addConstraintCenteringXWithOffset(0)
    }

    @discardableResult
    func addConstraintCenteringY() -> NSLayoutConstraint? {
        self.addConstraintCenteringYWithOffset(0)
    }

    @discardableResult
    func addConstraintCenteringXY() -> [NSLayoutConstraint]? {
        self.addConstraintCenteringXYWithOffset(CGSize.zero)
    }

    @discardableResult
    func addConstraintCenteringXWithOffset(_ offset: Float) -> NSLayoutConstraint? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraint = NSLayoutConstraint(item: self, attribute: .centerX, relatedBy: .equal, toItem: superview, attribute: .centerX, multiplier: 1.0, constant: offset.cgFloat)
            superview.addConstraint(constraint)
            return constraint
        }
        return nil
    }

    @discardableResult
    func addConstraintCenteringYWithOffset(_ offset: Float) -> NSLayoutConstraint? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraint = NSLayoutConstraint(item: self, attribute: .centerY, relatedBy: .equal, toItem: superview, attribute: .centerY, multiplier: 1.0, constant: offset.cgFloat)
            superview.addConstraint(constraint)
            return constraint
        }
        return nil
    }

    @discardableResult
    func addConstraintCenteringXYWithOffset(_ offset: CGSize) -> [NSLayoutConstraint]? {
        let constraint1 = self.addConstraintCenteringXWithOffset(offset.width.float)
        let constraint2 = self.addConstraintCenteringYWithOffset(offset.height.float)
        if let constraint1 = constraint1, let constraint2 = constraint2 {
            return [constraint1, constraint2]
        }
        return nil
    }

    @discardableResult
    func addConstraintFromView(_ fromView: OldView, format: String, distance: Float) -> NSLayoutConstraint? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraints = NSLayoutConstraint.constraints(withVisualFormat: format, options: NSLayoutConstraint.FormatOptions(), metrics: ["distance": distance], views: ["self": self, "fromView": fromView])
            superview.addConstraints(constraints)
            return constraints.first
        }
        return nil
    }

    @discardableResult
    func addConstraintFromViewTop(_ fromView: OldView, distance: Float) -> NSLayoutConstraint? {
        self.addConstraintFromView(fromView, format: "V:[self]-(distance)-[fromView]", distance: distance)
    }

    @discardableResult
    func addConstraintFromViewBottom(_ fromView: OldView, distance: Float) -> NSLayoutConstraint? {
        self.addConstraintFromView(fromView, format: "V:[fromView]-(distance)-[self]", distance: distance)
    }

    @discardableResult
    func addConstraintFromViewLeft(_ fromView: OldView, distance: Float) -> NSLayoutConstraint? {
        self.addConstraintFromView(fromView, format: "H:[self]-(distance)-[fromView]", distance: distance)
    }

    @discardableResult
    func addConstraintFromViewRight(_ fromView: OldView, distance: Float) -> NSLayoutConstraint? {
        self.addConstraintFromView(fromView, format: "H:[fromView]-(distance)-[self]", distance: distance)
    }

    @discardableResult
    func addConstraintAlignView(_ baseView: OldView, layoutAttribute: NSLayoutConstraint.Attribute, offset: Float = 0, multiplier: Float = 1.0) -> NSLayoutConstraint? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraint = NSLayoutConstraint(item: self, attribute: layoutAttribute, relatedBy: .equal, toItem: baseView, attribute: layoutAttribute, multiplier: CGFloat(multiplier), constant: offset.cgFloat)
            superview.addConstraint(constraint)
            return constraint
        }
        return nil
    }

    @discardableResult
    func addConstraintAlignViewTop(_ baseView: OldView, offset: Float) -> NSLayoutConstraint? {
        self.addConstraintAlignView(baseView, layoutAttribute: .top, offset: offset)
    }

    @discardableResult
    func addConstraintAlignViewBottom(_ baseView: OldView, offset: Float) -> NSLayoutConstraint? {
        self.addConstraintAlignView(baseView, layoutAttribute: .bottom, offset: offset)
    }

    @discardableResult
    func addConstraintAlignViewLeft(_ baseView: OldView, offset: Float) -> NSLayoutConstraint? {
        self.addConstraintAlignView(baseView, layoutAttribute: .left, offset: offset)
    }

    @discardableResult
    func addConstraintAlignViewRight(_ baseView: OldView, offset: Float) -> NSLayoutConstraint? {
        self.addConstraintAlignView(baseView, layoutAttribute: .right, offset: offset)
    }

    @discardableResult
    func addConstraintCenteringX(_ withView: OldView, offset: Float) -> NSLayoutConstraint? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraint =
                NSLayoutConstraint(item: self, attribute: .centerX, relatedBy: .equal, toItem: withView, attribute: .centerX, multiplier: 1, constant: offset.cgFloat)
            superview.addConstraint(constraint)
            return constraint
        }

        return nil
    }

    @discardableResult
    func addConstraintCenteringY(_ withView: OldView, offset: Float) -> NSLayoutConstraint? {
        if let superview = self.superview {
            self.translatesAutoresizingMaskIntoConstraints = false
            let constraint =
                NSLayoutConstraint(item: self, attribute: .centerY, relatedBy: .equal, toItem: withView, attribute: .centerY, multiplier: 1, constant: offset.cgFloat)
            superview.addConstraint(constraint)
            return constraint
        }

        return nil
    }

    func removeAllConstraints() {
        if self.constraints.count > 0 {
            self.removeConstraints(self.constraints)
        }
    }

    func constraintsForAttribute(_ attribute: NSLayoutConstraint.Attribute) -> [NSLayoutConstraint] {
        let predicate = NSPredicate(format: "firstAttribute = %d", attribute.rawValue)
        return self.constraints.filter { predicate.evaluate(with: $0) }
    }

    func constraintForAttribute(_ attribute: NSLayoutConstraint.Attribute, firstItem: OldView, secondItem: OldView?) -> NSLayoutConstraint? {
        var predicate: NSPredicate
        if let secondItem = secondItem {
            predicate = NSPredicate(format: "firstAttribute = %d AND firstItem = %@ AND secondItem = %@", attribute.rawValue, firstItem, secondItem)
        } else {
            predicate = NSPredicate(format: "firstAttribute = %d AND firstItem = %@", attribute.rawValue, firstItem)
        }
        return constraints.filter { predicate.evaluate(with: $0) }.first
    }
}

extension UILayoutPriority {
    static func + (lhs: UILayoutPriority, rhs: Float) -> UILayoutPriority {
        .init(lhs.rawValue + rhs)
    }

    static func - (lhs: UILayoutPriority, rhs: Float) -> UILayoutPriority {
        .init(lhs.rawValue - rhs)
    }
}

extension OldView {
    func addSubview(views: OldView...) {
        views.forEach { addSubview($0) }
    }
}
