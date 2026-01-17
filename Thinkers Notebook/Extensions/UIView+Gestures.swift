//
//  UIView+Gestures.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 21/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

extension UIControl.Event: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }
}

internal extension UIGestureRecognizer.State {
    static let all = [
        possible, began, changed, ended, cancelled, failed
    ]
}

internal extension UIGestureRecognizer {
    func clone() -> Self {
        let clone = type(of: self).init()
        
        downcast(self, and: clone, toValue: UILongPressGestureRecognizer.self) {
            $1.numberOfTapsRequired    = $0.numberOfTapsRequired
            $1.numberOfTouchesRequired = $0.numberOfTouchesRequired
            $1.minimumPressDuration    = $0.minimumPressDuration
            $1.allowableMovement       = $0.allowableMovement
        }
        
        downcast(self, and: clone, toValue: UIPanGestureRecognizer.self) {
            $1.maximumNumberOfTouches = $0.maximumNumberOfTouches
            $1.minimumNumberOfTouches = $0.minimumNumberOfTouches
        }
        
        downcast(self, and: clone, toValue: UIScreenEdgePanGestureRecognizer.self) {
            $1.edges = $0.edges
        }
        
        downcast(self, and: clone, toValue: UISwipeGestureRecognizer.self) {
            $1.direction               = $0.direction
            $1.numberOfTouchesRequired = $0.numberOfTouchesRequired
        }
        
        downcast(self, and: clone, toValue: UITapGestureRecognizer.self) {
            $1.numberOfTapsRequired    = $0.numberOfTapsRequired
            $1.numberOfTouchesRequired = $0.numberOfTouchesRequired
        }
        
        return clone
    }
    
    fileprivate func downcast<T, U>(_ first: T, and second: T, toValue: U.Type, block: (U, U) -> Void) {
        if let first = first as? U, let second = second as? U {
            block(first, second)
        }
    }
}

internal extension NSObject {
    func synchronized(_ block: () -> Void) {
        objc_sync_enter(self); defer { objc_sync_exit(self) }
        block()
    }
}

extension UIView {
    @discardableResult
    func on<T: UIGestureRecognizer>(_ gesture: T, _ callback: @escaping (T) -> Void) -> Self {
        let actor = Actor(gesture: gesture, callback: callback)
        
        addGestureRecognizer(actor, gesture)
        
        return self
    }
    
    @discardableResult
    func on<T: UIGestureRecognizer>(_ gesture: T, _ state: UIGestureRecognizer.State, _ callback: @escaping (T) -> Void) -> Self {
        let actor = Actor(gesture: gesture, states: [state], callback: callback)
        
        addGestureRecognizer(actor, gesture)
        
        return self
    }
    
    @discardableResult
    func on<T: UIGestureRecognizer>(_ gesture: T, _ states: [UIGestureRecognizer.State], _ callback: @escaping (T) -> Void) -> Self {
        let actor = Actor(gesture: gesture, states: states, callback: callback)
        
        addGestureRecognizer(actor, gesture)
        
        return self
    }
    
    @discardableResult
    func on<T: UIGestureRecognizer>(_ gesture: T, _ callbacks: [UIGestureRecognizer.State: (T) -> Void]) -> Self {
        let actor = Actor(gesture: gesture, callbacks: callbacks)
        
        addGestureRecognizer(actor, gesture)
        
        return self
    }
    
    fileprivate func addGestureRecognizer<T>(_ actor: Actor<T>, _ gesture: T) {
        guard let proxy = actor.proxy else { return }
        
        gesture.addTarget(proxy, action: .recognized)
        addGestureRecognizer(gesture)
    }
}

// MARK: Remove gesture recognizer
public extension UIView {
    
    @discardableResult
    func off(_ gesture: UIGestureRecognizer) -> Self {
        removeGestureRecognizer(gesture)
        
        return self
    }
    
    @discardableResult
    func off<T: UIGestureRecognizer>(_ gestureType: T.Type) -> Self {
        guard let gestures = gestureRecognizers else { return self }
        
        for gesture in gestures where gesture is T {
            removeGestureRecognizer(gesture)
        }
        
        return self
    }
    
    @discardableResult
    func off() -> Self {
        guard let gestures = gestureRecognizers else { return self }
        
        for gesture in gestures {
            removeGestureRecognizer(gesture)
        }
        
        return self
    }
}

// MARK: Long press shorthand methods
public extension UIView {
    typealias LongPressCallback = (UILongPressGestureRecognizer) -> Void
    
    fileprivate var longPress: UILongPressGestureRecognizer {
        return UILongPressGestureRecognizer()
    }
    
    @discardableResult
    func longPress(_ callback: @escaping LongPressCallback) -> Self {
        return on(longPress, callback)
    }
    
    @discardableResult
    func longPress(_ state: UIGestureRecognizer.State, _ callback: @escaping LongPressCallback) -> Self {
        return on(longPress, state, callback)
    }
    
    @discardableResult
    func longPress(_ states: [UIGestureRecognizer.State], _ callback: @escaping LongPressCallback) -> Self {
        return on(longPress, states, callback)
    }
    
    @discardableResult
    func longPress(_ callbacks: [UIGestureRecognizer.State: LongPressCallback]) -> Self {
        return on(longPress, callbacks)
    }
}

// MARK: Pan shorthand methods
public extension UIView {
    typealias PanCallback = (UIPanGestureRecognizer) -> Void
    
    fileprivate var pan: UIPanGestureRecognizer {
        return UIPanGestureRecognizer()
    }
    
    @discardableResult
    func pan(_ callback: @escaping PanCallback) -> Self {
        return on(pan, callback)
    }
    
    @discardableResult
    func pan(_ state: UIGestureRecognizer.State, _ callback: @escaping PanCallback) -> Self {
        return on(pan, state, callback)
    }
    
    @discardableResult
    func pan(_ states: [UIGestureRecognizer.State], _ callback: @escaping PanCallback) -> Self {
        return on(pan, states, callback)
    }
    
    @discardableResult
    func pan(_ callbacks: [UIGestureRecognizer.State: PanCallback]) -> Self {
        return on(pan, callbacks)
    }
}

// MARK: Pinch shorthand methods
public extension UIView {
    typealias PinchCallback = (UIPinchGestureRecognizer) -> Void
    
    fileprivate var pinch: UIPinchGestureRecognizer {
        return UIPinchGestureRecognizer()
    }
    
    @discardableResult
    func pinch(_ callback: @escaping PinchCallback) -> Self {
        return on(pinch, callback)
    }
    
    @discardableResult
    func pinch(_ state: UIGestureRecognizer.State, _ callback: @escaping PinchCallback) -> Self {
        return on(pinch, state, callback)
    }
    
    @discardableResult
    func pinch(_ states: [UIGestureRecognizer.State], _ callback: @escaping PinchCallback) -> Self {
        return on(pinch, states, callback)
    }
    
    @discardableResult
    func pinch(_ callbacks: [UIGestureRecognizer.State: PinchCallback]) -> Self {
        return on(pinch, callbacks)
    }
}

// MARK: Rotation shorthand methods

public extension UIView {
    typealias RotationCallback = (UIRotationGestureRecognizer) -> Void
    
    fileprivate var rotation: UIRotationGestureRecognizer {
        return UIRotationGestureRecognizer()
    }
    
    @discardableResult
    func rotation(_ callback: @escaping RotationCallback) -> Self {
        return on(rotation, callback)
    }
    
    @discardableResult
    func rotation(_ state: UIGestureRecognizer.State, _ callback: @escaping RotationCallback) -> Self {
        return on(rotation, state, callback)
    }
    
    @discardableResult
    func rotation(_ states: [UIGestureRecognizer.State], _ callback: @escaping RotationCallback) -> Self {
        return on(rotation, states, callback)
    }
    
    @discardableResult
    func rotation(_ callbacks: [UIGestureRecognizer.State: RotationCallback]) -> Self {
        return on(rotation, callbacks)
    }
}

// MARK: Swipe shorthand methods
public extension UIView {
    typealias SwipeCallback = (UISwipeGestureRecognizer) -> Void
    
    fileprivate var swipe: UISwipeGestureRecognizer {
        return UISwipeGestureRecognizer()
    }
    
    @discardableResult
    func swipe(_ callback: @escaping SwipeCallback) -> Self {
        return on(swipe, callback)
    }
    
    @discardableResult
    func swipe(_ state: UIGestureRecognizer.State, _ callback: @escaping SwipeCallback) -> Self {
        return on(swipe, state, callback)
    }
    
    @discardableResult
    func swipe(_ states: [UIGestureRecognizer.State], _ callback: @escaping SwipeCallback) -> Self {
        return on(swipe, states, callback)
    }
    
    @discardableResult
    func swipe(_ callbacks: [UIGestureRecognizer.State: SwipeCallback]) -> Self {
        return on(swipe, callbacks)
    }
}

// MARK: Tap shorthand methods
public extension UIView {
    typealias TapCallback = (UITapGestureRecognizer) -> Void
    
    fileprivate var tap: UITapGestureRecognizer {
        let gesture = UITapGestureRecognizer()
        gesture.cancelsTouchesInView = false
        return gesture
    }
    
    @discardableResult
    func tap(_ callback: @escaping TapCallback) -> Self {
        return on(tap, callback)
    }
    
    @discardableResult
    func tap(_ state: UIGestureRecognizer.State, _ callback: @escaping TapCallback) -> Self {
        return on(tap, state, callback)
    }
    
    @discardableResult
    func tap(_ states: [UIGestureRecognizer.State], _ callback: @escaping TapCallback) -> Self {
        return on(tap, states, callback)
    }
    
    @discardableResult
    func tap(_ callbacks: [UIGestureRecognizer.State: TapCallback]) -> Self {
        return on(tap, callbacks)
    }
}

// MARK: Actor
private protocol Triggerable {
    func trigger(_ gesture: UIGestureRecognizer)
}

private struct Actor<T: UIGestureRecognizer>: Triggerable {
    typealias State = UIGestureRecognizer.State
    typealias Callback = (T) -> Void
    
    var callbacks: [State: Callback] = [:]
    
    var proxy: Proxy?
    
    init(gesture: T, states: [State] = State.all, callback: @escaping Callback) {
        let gesture = gesture.proxy == nil ? gesture : gesture.clone()
        
        for state in states {
            self.callbacks[state] = callback
        }
        
        self.proxy = Proxy(actor: self, gesture: gesture)
    }
    
    init(gesture: T, callbacks: [State: Callback]) {
        let gesture = gesture.proxy == nil ? gesture : gesture.clone()
        
        self.callbacks = callbacks
        self.proxy = Proxy(actor: self, gesture: gesture)
    }
    
    func trigger(_ gesture: UIGestureRecognizer) {
        if let gesture = gesture as? T, let callback = callbacks[gesture.state] {
            callback(gesture)
        }
    }
}

// MARK: Proxy
private var key = "com.gesture"

extension UIGestureRecognizer {
    fileprivate var proxy: Proxy? {
        get {
            var proxy: Proxy?
            
            synchronized {
                proxy = objc_getAssociatedObject(self, &key) as? Proxy
            }
            
            return proxy
        }
        
        set {
            synchronized {
                objc_setAssociatedObject(self, &key, newValue, .OBJC_ASSOCIATION_RETAIN)
            }
        }
    }
}

private class Proxy: NSObject {
    var actor: Triggerable?
    
    init(actor: Triggerable, gesture: UIGestureRecognizer) {
        super.init()
        self.actor = actor
        gesture.proxy = self
    }
    
    @objc func recognized(_ gesture: UIGestureRecognizer) {
        actor?.trigger(gesture)
    }
}

private extension Selector {
    static let recognized = #selector(Proxy.recognized(_:))
}
