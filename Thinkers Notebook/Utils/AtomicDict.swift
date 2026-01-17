//
//  AtomicDict.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

public class AtomicDict<Key: Hashable, Value>: CustomDebugStringConvertible {
    
    private var dictStorage = [Key: Value]()

    private let queue = DispatchQueue(label: "com.thinkers.\(UUID().uuidString)", qos: .utility, attributes: .concurrent,
                                      autoreleaseFrequency: .inherit, target: .global())

    public init() {}

    public subscript(key: Key) -> Value? {
        get { queue.sync { dictStorage[key] }}
        set { queue.async(flags: .barrier) { [weak self] in self?.dictStorage[key] = newValue } }
    }

    public var debugDescription: String {
        return dictStorage.debugDescription
    }

    var values: [Value] {
        return Array(dictStorage.values)
    }
}
