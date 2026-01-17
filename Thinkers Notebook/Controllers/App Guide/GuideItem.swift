//
//  GuideItem.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct GuideItem {

    var identifier = UUID().uuidString
    var image: UIImage?
    var gifName: String?
    var imageURL: String?
    var gifURL: String?
    var title: String
    var text: [String]
    var buttonTitle: String?
    var buttonAction: (() -> Void)?
    var buttonURL: String?
    var customAction: String?
    var customActionText: String?

    enum CodingKeys: String, CodingKey {
        case identifier = "identifier"
        case image = "image"
        case imageURL = "image_url"
        case gifURL = "gif_url"
        case title = "title"
        case description = "description"
        case text = "text"
        case buttonTitle = "button_title"
        case buttonAction = "button_action"
        case buttonURL = "button_url"
        case order = "order"
        case customAction = "custom_action"
        case customActionText = "custom_action_text"
    }
}

extension GuideItem: Hashable {

    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }

    static func == (lhs: GuideItem, rhs: GuideItem) -> Bool {
        return lhs.identifier == rhs.identifier
    }
}
