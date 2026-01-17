//
//  Array+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/06/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension Array where Element: Comparable {
    func containsSameElements(as other: [Element]) -> Bool {
        return self.count == other.count && self.sorted() == other.sorted()
    }
}
