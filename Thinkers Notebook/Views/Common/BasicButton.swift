//
//  BasicButton.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 01/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

public typealias ButtonTappedClosure = ((PressButton) -> Void)

public protocol PressButtonDelegate: AnyObject {
    func buttonTapped(_ button: PressButton)

    func button(_ button: PressButton, forceDidChangeFrom oldForce: CGFloat, to newForce: CGFloat)
    func button(_ button: PressButton, forceLevelDidChangeFrom oldLevel: Int, to newLevel: Int)
}

extension PressButtonDelegate {
    func buttonTapped(button: PressButton) { }

    func button(_ button: PressButton, forceDidChangeFrom oldForce: CGFloat, to newForce: CGFloat) { }
    func button(_ button: PressButton, forceLevelDidChangeFrom oldLevel: Int, to newLevel: Int) { }
}

open class PressButton: UIView {
    public weak var delegate: PressButtonDelegate?

    public var identifier: Any?

    public var minimalScale: CGFloat = 0.618
    public var targetForScale: CGPoint?

    public var animationDuration: TimeInterval = 1.0
    public var animationDampingRatio: CGFloat = 0.382
    public var animationInitialVelocity: CGFloat = 0.618

    public var touchSize: CGSize?
    public var isEnabled: Bool = true {
        didSet {
            backgroundColor = isEnabled ? enabledBackgroundColor : disabledBackgroundColor
        }
    }
    public var waitTillTheEndOfTheAnimation: Bool = false

    let contentView = UIView()

    private var isCandidateForTap: Bool = false
    private var isPressing: Bool = false {
        didSet {
            internalButtonPressingClosure?(isPressing)
        }
    }

    // MARK: - Overriden Properties

    override open var clipsToBounds: Bool {
        get { contentView.clipsToBounds }
        set { contentView.clipsToBounds = newValue }
    }

    open var disabledBackgroundColor = UIColor.lightGray
    open var enabledBackgroundColor = UIColor.systemBlue

    override open var backgroundColor: UIColor? {
        get { contentView.backgroundColor }
        set { contentView.backgroundColor = newValue }
    }

    // MARK: - Button Tapped
    private var internalButtonTappedClosure: ButtonTappedClosure?

    public func setButtonTappedClosure(_ closure: ButtonTappedClosure?) {
        internalButtonTappedClosure = closure
    }

    public var buttonTappedClosure: ButtonTappedClosure? {
        internalButtonTappedClosure
    }

    // MARK: - Button Pressing

    public typealias ButtonPressingClosure = ((Bool) -> Void)
    private var internalButtonPressingClosure: ButtonPressingClosure?

    public func setButtonPressingClosure(_ closure: ButtonPressingClosure?) {
        internalButtonPressingClosure = closure
    }

    // MARK: - Real Deal

    override public init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(contentView)
    }

    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        addSubview(contentView)
    }

    override open func layoutSubviews() {
        super.layoutSubviews()
        if contentView.bounds.size != bounds.size {
            contentView.bounds.size = bounds.size
        }
        contentView.center = CGPoint(x: bounds.midX, y: bounds.midY)
    }

    override open var canBecomeFirstResponder: Bool {
        true
    }

    private func tappingOn() {
        guard isPressing == false else { return }
        isPressing = true

        var transform = CGAffineTransform.identity
        if let targetForScale = self.targetForScale {
            transform = transform.translatedBy(x: targetForScale.x - self.contentView.center.x,
                                               y: targetForScale.y - self.contentView.center.y)
        }

        transform = transform.scaledBy(x: self.minimalScale, y: self.minimalScale)

        if let targetForScale = self.targetForScale {
            transform = transform.translatedBy(x: -(targetForScale.x - self.contentView.center.x),
                                               y: -(targetForScale.y - self.contentView.center.y))
        }

        UIView.animate(withDuration: animationDuration,
                       delay: 0.0,
                       usingSpringWithDamping: animationDampingRatio,
                       initialSpringVelocity: animationInitialVelocity,
                       options: [.beginFromCurrentState, .allowUserInteraction, .curveEaseInOut],
                       animations: {
                        self.contentView.transform = transform
        })
    }

    private func tappingOff(completion: (() -> Void)? = nil) {
        guard isPressing else { return }
        isPressing = false

        UIView.animate(withDuration: animationDuration,
                       delay: 0.0,
                       usingSpringWithDamping: animationDampingRatio,
                       initialSpringVelocity: animationInitialVelocity,
                       options: [.beginFromCurrentState, .allowUserInteraction, .curveEaseInOut],
                       animations: {
                        self.contentView.transform = CGAffineTransform.identity
        },
                       completion: { _ in
                        completion?()
        })
    }

    override open func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard isEnabled else { return }

        updateForce(from: touches)

        if isAnyOfThoseTouchesInTheTouchBounds(touches: touches) {
            tappingOn()
            isCandidateForTap = true
        } else {
            tappingOff()
        }
    }

    override open func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard isEnabled else { return }

        updateForce(from: touches)

        if isAnyOfThoseTouchesInTheTouchBounds(touches: touches) {
            tappingOn()
            isCandidateForTap = true
        } else {
            tappingOff()
            isCandidateForTap = false
        }
    }

    override open func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard isEnabled else { return }

        resetForceLevels()

        if waitTillTheEndOfTheAnimation {
            tappingOff(completion: {
                if self.isCandidateForTap {
                    self.isCandidateForTap = false
                    self.delegate?.buttonTapped(button: self)
                    self.internalButtonTappedClosure?(self)
                }
            })
            return
        }

        tappingOff()
        if isCandidateForTap {
            isCandidateForTap = false
            delegate?.buttonTapped(self)
            self.internalButtonTappedClosure?(self)
        }
    }

    override open func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        guard isEnabled else { return }

        resetForceLevels()

        tappingOff()
        isCandidateForTap = false
    }

    private func isAnyOfThoseTouchesInTheTouchBounds(touches: Set<UITouch>) -> Bool {
        let boundsForTouch = touchBounds

        let result = touches.contains { touch -> Bool in
            let location = touch.location(in: self)
            return boundsForTouch.contains(location)
        }

        return result
    }

    override open func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        touchBounds.contains(point)
    }

    private var touchBounds: CGRect {
        guard let touchSize = touchSize else { return bounds }

        var touchBounds = CGRect.zero
        touchBounds.size = touchSize
        touchBounds.origin.x = (bounds.size.width - touchSize.width) / 2.0
        touchBounds.origin.y = (bounds.size.height - touchSize.height) / 2.0

        return touchBounds
    }

    // MARK: - Force Touch

    static var firstForceThreshold: CGFloat?
    static var secondForceThreshold: CGFloat?

    var firstForceThreshold: CGFloat?
    var secondForceThreshold: CGFloat?

    private var internalFirstForceThreshold: CGFloat? {
        firstForceThreshold ?? PressButton.firstForceThreshold
    }

    private var internalSecondForceThreshold: CGFloat? {
        secondForceThreshold ?? PressButton.secondForceThreshold
    }

    private(set) var currentForce: CGFloat = 0 { didSet { forceDidChange(from: oldValue, to: currentForce) } }
    private(set) var currentMaximumPossibleForce: CGFloat?
    private(set) var currentForceLevel: Int = 0 { didSet { forceLevelDidChange(from: oldValue, to: currentForceLevel) } }

    private func updateForce(from touches: Set<UITouch>) {
        currentForce = highestForce(from: touches)
        currentMaximumPossibleForce = highestMaximumPossibleForce(from: touches)
        currentForceLevel = levelFromForce(currentForce)
    }

    private func highestForce(from touches: Set<UITouch>) -> CGFloat {
        guard touches.count > 0 else { return 0.0 }

        var force: CGFloat = 0.0
        touches.forEach { touch in
            force = max(touch.force, force)
        }

        return force
    }

    private func highestMaximumPossibleForce(from touches: Set<UITouch>) -> CGFloat? {
        guard touches.count > 0 else { return nil }

        var maximumPossibleForce: CGFloat = 0.0
        touches.forEach { touch in
            maximumPossibleForce = max(touch.maximumPossibleForce, maximumPossibleForce)
        }

        return maximumPossibleForce
    }

    private func levelFromForce(_ force: CGFloat) -> Int {
        guard let internalFirstForceThreshold = internalFirstForceThreshold else { return 0 }

        var level = 0

        if force >~= internalFirstForceThreshold { level = 1 }
        if let internalSecondForceThreshold = internalSecondForceThreshold, force >~= internalSecondForceThreshold { level = 2 }

        return level
    }

    private func resetForceLevels() {
        currentForce = 0.0
        currentMaximumPossibleForce = nil
        currentForceLevel = 0
    }

    // MARK: - Force Touch Delegate & Closures

    private func forceDidChange(from oldForce: CGFloat, to newForce: CGFloat) {
        delegate?.button(self, forceDidChangeFrom: oldForce, to: newForce)
    }

    private func forceLevelDidChange(from oldLevel: Int, to newLevel: Int) {
        delegate?.button(self, forceLevelDidChangeFrom: oldLevel, to: newLevel)
    }

    public typealias ForceDidChangeClosure = (CGFloat) -> Void
    private var internalForceDidChangeClosure: ForceDidChangeClosure?

    public func setForceDidChangeClosure(_ closure: ForceDidChangeClosure?) {
        internalForceDidChangeClosure = closure
    }

    public var forceDidChangeClosure: ForceDidChangeClosure? {
        internalForceDidChangeClosure
    }

    public typealias ForceLevelDidChangeClosure = (CGFloat) -> Void
    private var internalForceLevelDidChangeClosure: ForceLevelDidChangeClosure?

    public func setForceLevelDidChangeClosure(_ closure: ForceLevelDidChangeClosure?) {
        internalForceLevelDidChangeClosure = closure
    }

    public var forceLevelDidChangeClosure: ForceLevelDidChangeClosure? {
        internalForceLevelDidChangeClosure
    }
}

infix operator =~= : ComparisonPrecedence
infix operator !=~= : ComparisonPrecedence

infix operator >~= : ComparisonPrecedence
infix operator !>~= : ComparisonPrecedence

infix operator <~= : ComparisonPrecedence
infix operator !<~= : ComparisonPrecedence

public extension FloatingPoint {
    static func =~= (lhs: Self, rhs: Self) -> Bool {
        if lhs == rhs { return true }
        let epsilon: Self = max(lhs.ulp, rhs.ulp)
        var difference = lhs - rhs
        if difference < 0 {
            difference = rhs - lhs
        }
        return difference < epsilon
    }

    static func !=~= (lhs: Self, rhs: Self) -> Bool {
        !(lhs =~= rhs)
    }

    static func >~= (lhs: Self, rhs: Self) -> Bool {
        if lhs >= rhs { return true }
        return lhs =~= rhs
    }

    static func !>~= (lhs: Self, rhs: Self) -> Bool {
        !(lhs >~= rhs)
    }

    static func <~= (lhs: Self, rhs: Self) -> Bool {
        if lhs <= rhs { return true }
        return lhs =~= rhs
    }

    static func !<~= (lhs: Self, rhs: Self) -> Bool {
        !(lhs <~= rhs)
    }
}
