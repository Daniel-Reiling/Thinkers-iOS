//
//  BaseImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher

class BaseKingfisherImageView: UIImageView {

    enum TransitionType {
        case fade
        case none
    }

    enum ImageDownsamplingOption {

        /// Downsamples image to 50 * 50
        case small

        /// Downsamples image to 200 x 200
        case medium

        /// Downsamples image to 1000 x 1000
        case large

        /// Applys no downsampling to image
        case none
    }

    // MARK: - Private Properties
    private var downloadTask: DownloadTask?

    // MARK: - Public Methods

    /// Set image using Firebase Storage file name
    func setImage(withStorageName name: String) {

    }

}
