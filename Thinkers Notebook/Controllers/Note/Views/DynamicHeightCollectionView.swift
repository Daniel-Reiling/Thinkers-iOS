//
//  DynamicHeightCollectionView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class DynamicHeightCollectionView: UICollectionView {

    // MARK: - UICollectionView
    override class func awakeFromNib() {
        super.awakeFromNib()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        self.invalidateIntrinsicContentSize()
    }

    override var intrinsicContentSize: CGSize {
        return contentSize
    }
}
