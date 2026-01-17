//
//  GuideSection.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct GuideSection: Hashable {

    var identifier = UUID().uuidString
    var image: UIImage?
    var imageURL: String?
    var title: String
    var description: String
    var order: Int
    var items: [GuideItem]

    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }

    static func == (lhs: GuideSection, rhs: GuideSection) -> Bool {
        return lhs.identifier == rhs.identifier
    }
}
