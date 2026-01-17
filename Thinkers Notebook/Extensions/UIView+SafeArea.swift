//
//  UIView+SafeArea.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 01/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

protocol LayoutGuideProvider {
    var leadingAnchor: NSLayoutXAxisAnchor { get }
    var trailingAnchor: NSLayoutXAxisAnchor { get }
    var leftAnchor: NSLayoutXAxisAnchor { get }
    var rightAnchor: NSLayoutXAxisAnchor { get }
    var topAnchor: NSLayoutYAxisAnchor { get }
    var bottomAnchor: NSLayoutYAxisAnchor { get }
    var widthAnchor: NSLayoutDimension { get }
    var heightAnchor: NSLayoutDimension { get }
    var centerXAnchor: NSLayoutXAxisAnchor { get }
    var centerYAnchor: NSLayoutYAxisAnchor { get }
}

extension UIView: LayoutGuideProvider { }
extension UILayoutGuide: LayoutGuideProvider { }

extension UIView {
    var compatibleSafeAreaLayoutGuide: LayoutGuideProvider {
        if #available(iOS 11, *) {
            return safeAreaLayoutGuide
        } else {
            return self
        }
    }
}

public extension UIView {
    private func constraintEqual(edge: UIRectEdge, guide: LayoutGuideProvider) -> NSLayoutConstraint? {
        switch edge {
        case .top:
            return topAnchor.constraint(equalTo: guide.topAnchor)

        case .left:
            return leftAnchor.constraint(equalTo: guide.leftAnchor)

        case .bottom:
            return bottomAnchor.constraint(equalTo: guide.bottomAnchor)

        case .right:
            return rightAnchor.constraint(equalTo: guide.rightAnchor)

        default:
            return nil
        }
    }

    private func constraintLessThanOrEqual(edge: UIRectEdge, guide: LayoutGuideProvider) -> NSLayoutConstraint? {
        switch edge {
        case .top:
            return topAnchor.constraint(lessThanOrEqualTo: guide.topAnchor)

        case .left:
            return leftAnchor.constraint(lessThanOrEqualTo: guide.leftAnchor)

        case .bottom:
            return bottomAnchor.constraint(lessThanOrEqualTo: guide.bottomAnchor)

        case .right:
            return rightAnchor.constraint(lessThanOrEqualTo: guide.rightAnchor)

        default:
            return nil
        }
    }

    private func constraintGraterThanOrEqual(edge: UIRectEdge, guide: LayoutGuideProvider) -> NSLayoutConstraint? {
        switch edge {
        case .top:
            return topAnchor.constraint(greaterThanOrEqualTo: guide.topAnchor)

        case .left:
            return leftAnchor.constraint(greaterThanOrEqualTo: guide.leftAnchor)

        case .bottom:
            return bottomAnchor.constraint(greaterThanOrEqualTo: guide.bottomAnchor)

        case .right:
            return rightAnchor.constraint(greaterThanOrEqualTo: guide.rightAnchor)

        default:
            return nil
        }
    }

    @discardableResult
    private func addConstraintWithSafeArea(
        edge: UIRectEdge,
        priority: UILayoutPriority = .required,
        constant: Float = 0.0,
        relation: NSLayoutConstraint.Relation = .equal) -> NSLayoutConstraint? {
        guard let guide = superview?.compatibleSafeAreaLayoutGuide else { return nil }
        var constraint: NSLayoutConstraint?
        switch relation {
        case .equal:
            constraint = constraintEqual(edge: edge, guide: guide)

        case .lessThanOrEqual:
            constraint = constraintLessThanOrEqual(edge: edge, guide: guide)

        case .greaterThanOrEqual:
            constraint = constraintGraterThanOrEqual(edge: edge, guide: guide)
        @unknown default:
            return nil
        }

        constraint?.priority = priority
        constraint?.isActive = true
        constraint?.constant = constant.cgFloat

        return constraint
    }

    @discardableResult
    func addConstraintFromTopSafeArea(
        priority: UILayoutPriority = .required,
        constant: Float = 0.0,
        relation: NSLayoutConstraint.Relation = .equal) -> NSLayoutConstraint? {
        addConstraintWithSafeArea(
            edge: .top, priority: priority, constant: constant, relation: relation
        )
    }

    @discardableResult
    func addConstraintFromBottomSafeArea(
        priority: UILayoutPriority = .required,
        constant: Float = 0.0,
        relation: NSLayoutConstraint.Relation = .equal) -> NSLayoutConstraint? {
        addConstraintWithSafeArea(
            edge: .bottom, priority: priority, constant: constant, relation: relation
        )
    }

    @discardableResult
    func addConstraintFromLeftSafeArea(
        priority: UILayoutPriority = .required,
        constant: Float = 0.0,
        relation: NSLayoutConstraint.Relation = .equal) -> NSLayoutConstraint? {
        addConstraintWithSafeArea(
            edge: .left, priority: priority, constant: constant, relation: relation
        )
    }

    @discardableResult
    func addConstraintFromRightSafeArea(
        priority: UILayoutPriority = .required,
        constant: Float = 0.0,
        relation: NSLayoutConstraint.Relation = .equal) -> NSLayoutConstraint? {
        addConstraintWithSafeArea(
            edge: .right, priority: priority, constant: constant, relation: relation
        )
    }
}
