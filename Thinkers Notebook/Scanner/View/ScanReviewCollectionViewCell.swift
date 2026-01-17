//
//  ScanReviewCollectionViewCell.swift
//  Scanner
//
//  Created by Daniel Reiling on 1/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ScanReviewCollectionViewCell: UICollectionViewCell {
    // MARK: - Private Properties
    var image: UIImage?
    var imageView: UIImageView!
    var scrollView: UIScrollView!

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        setupScrollView()
        setZoomScale(for: scrollView.bounds.size)
        scrollView.zoomScale = scrollView.minimumZoomScale
        recenterImage()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        scrollView?.frame = contentView.bounds
        recenterImage()
    }

    // MARK: - Public Methods
    func update(image: UIImage) {
        imageView?.removeFromSuperview()
        scrollView?.removeFromSuperview()

        imageView = nil
        scrollView = nil

        self.image = image

        setupScrollView()
        setZoomScale(for: scrollView.bounds.size)
        scrollView.zoomScale = scrollView.minimumZoomScale
        recenterImage()
    }

    // MARK: - Private Methods
    private func setupScrollView() {
        imageView = UIImageView(image: image)
        imageView.backgroundColor = .red
        scrollView = UIScrollView(frame: contentView.bounds)
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scrollView.backgroundColor = .black
        scrollView.contentSize = imageView.bounds.size
        scrollView.delegate = self
        scrollView.addSubview(imageView)
        contentView.addSubview(scrollView)
    }

    private func setZoomScale(for scrollViewSize: CGSize) {
        let imageSize = imageView.bounds.size
        let widthScale = scrollViewSize.width / imageSize.width
        let heightScale = scrollViewSize.height / imageSize.height
        let minimumScale = min(widthScale, heightScale)

        scrollView.minimumZoomScale = minimumScale
        scrollView.maximumZoomScale = 3.0
    }

    private func recenterImage() {
        let scrollViewSize = scrollView.bounds.size
        let imageViewSize = imageView.frame.size

        let horizontalSpace = imageViewSize.width < scrollViewSize.width ?
            (scrollViewSize.width - imageViewSize.width) / 2.0 : 0.0
        let verticalSpace = imageViewSize.height < scrollViewSize.height ?
            (scrollViewSize.height - imageViewSize.height) / 2.0 : 0.0

        scrollView.contentInset = UIEdgeInsets(top: verticalSpace,
                                               left: horizontalSpace,
                                               bottom: verticalSpace,
                                               right: horizontalSpace)
    }
}

// MARK: - UIScrollViewDelegate
extension ScanReviewCollectionViewCell: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        recenterImage()
    }
}
