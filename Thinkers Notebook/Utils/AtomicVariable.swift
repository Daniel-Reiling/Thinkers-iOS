//
//  AtomicVariable.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 06/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class AtomicVariable<T> {
    private var _value: T
    private let lock: Lock = SpinLock()

    var value: T {
        get {
            lock.lock()
            let currentValue = _value
            lock.unlock()
            return currentValue
        }
        set {
            lock.lock()
            _value = newValue
            lock.unlock()
        }
    }

    init(_ value: T) {
        self._value = value
    }
}

protocol Lock {
    func lock()
    func unlock()
}

final class SpinLock: Lock {
    private var unfairLock = os_unfair_lock_s()

    func lock() {
        os_unfair_lock_lock(&unfairLock)
    }

    func unlock() {
        os_unfair_lock_unlock(&unfairLock)
    }
}
