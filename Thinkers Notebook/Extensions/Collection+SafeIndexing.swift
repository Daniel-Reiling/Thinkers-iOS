//
//  Collection+SafeIndexing.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension Collection {
    
    /// Returns the element at the specified index if it is within bounds, otherwise nil.
    subscript (safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
