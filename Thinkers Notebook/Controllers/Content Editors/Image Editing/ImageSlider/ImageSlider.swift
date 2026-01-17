//
//  ImageSlider.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ImageSlider: UIView {

    // MARK: - UI
    var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.isPagingEnabled = true
        return scrollView
    }()

    // MARK: - Public Methods

    /// Returns the index of the current image being viewed
    var currentImageIndex: Int {
        return Int(scrollView.contentOffset.x / scrollView.bounds.size.width)
    }

    /// Returns the image being currently viewed
    var currentImage: UIImage {
        return images[currentImageIndex]
    }

    // MARK: - Private Properties
    private var images: [UIImage] = []
    private var imageScrollViews: [ImageScrollView] = []

    // MARK: - Initializers
    init() {
        super.init(frame: CGRect.zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func setImages(_ images: [UIImage]) {
        reset()
        self.images = images
        self.updateUI()
    }

    func updateImage(at index: Int, toImage image: UIImage) {
        images[index] = image
        imageScrollViews[safe: index]?.display(image: image)
    }

    func viewForImage(at index: Int) -> ImageScrollView? {
        return imageScrollViews[index]
    }

    func frameForImage(at index: Int, inView view: UIView) -> CGRect? {
        guard let imageFrame = imageScrollViews[index].zoomView?.contentClippingRect else { return nil }
        let adjustedFrame = convert(imageFrame, to: view)
        return adjustedFrame
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .systemBackground

        addSubview(scrollView)
        scrollView.addConstraintFromTop(0.0, toBottom: 0.0)
        scrollView.addConstraint(fromLeft: 0.0, toRight: 0.0)
    }

    private func reset() {
        for view in scrollView.subviews {
            view.removeFromSuperview()
        }
        imageScrollViews.removeAll()
    }

    private func updateUI() {
        var xOffset: CGFloat = 0.0
        for image in images {
            let imageScrollView = ImageScrollView(frame: CGRect(x: xOffset, y: 0, width: scrollView.bounds.size.width, height: scrollView.bounds.size.height))
            xOffset += scrollView.bounds.size.width
            imageScrollView.setup()
            imageScrollView.imageContentMode = .aspectFit
            imageScrollView.initialOffset = .center
            imageScrollView.display(image: image)
            scrollView.addSubview(imageScrollView)
            imageScrollViews.append(imageScrollView)
        }
        scrollView.contentSize = CGSize(width: xOffset, height: scrollView.bounds.size.height)
    }
}
