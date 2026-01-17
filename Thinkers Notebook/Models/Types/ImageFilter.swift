//
//  ImageFilter.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

enum ImageFilter: CaseIterable {

    case color
    case grayscale
    case blackAndWhite
    case photo

    var filterImage: UIImage {
        switch self {
        case .color: return Asset.colorFilter.image
        case .grayscale: return Asset.grayscaleFilter.image
        case .blackAndWhite: return Asset.blackandwhiteFilter.image
        case .photo: return Asset.photoFilter.image
        }
    }
}
