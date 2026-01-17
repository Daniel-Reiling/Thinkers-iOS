//
//  FixedWidthAspectFitImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/15/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class FixedWidthAspectFitImageView: BaseKingfisherImageView {

    // MARK: - Public Properties
    var onImageChanged: (() -> Void)?
    var fixedWidth: CGFloat?

    // MARK: - UIImageView
    override var image: UIImage? {
        didSet {
            super.image = image
            onImageChanged?()
        }
    }

    override var intrinsicContentSize: CGSize {
        let fixedWidth = self.fixedWidth ?? bounds.width

        guard let image = self.image else {
            return CGSize(width: fixedWidth, height: 1.0)
        }

        let returnHeight = ceil(image.size.height * (fixedWidth / image.size.width))
        return CGSize(width: fixedWidth, height: returnHeight)
    }
}
