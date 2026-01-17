//
//  FixedHeightAspectFitImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/12/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class FixedHeightAspectFitImageView: UIImageView {

    // MARK: - Public Properties
    var onImageChanged: (() -> Void)?

    override var image: UIImage? {
        didSet {
            super.image = image
            onImageChanged?()
        }
    }

    var fixedHeight: CGFloat = 40.0

    override var intrinsicContentSize: CGSize {

        guard let image = self.image else {
            return CGSize(width: 1.0, height: fixedHeight)
        }

        let returnWidth = ceil(image.size.width * (fixedHeight / image.size.height))
        return CGSize(width: returnWidth, height: fixedHeight)
    }

}
