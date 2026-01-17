//
//  CollectionViewItem.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct CollectionViewItem: Hashable {

    var uid: String
    var content: Any

    func hash(into hasher: inout Hasher) {
        hasher.combine(uid)
    }

    static func == (lhs: CollectionViewItem, rhs: CollectionViewItem) -> Bool {
        lhs.uid == rhs.uid
    }
}
