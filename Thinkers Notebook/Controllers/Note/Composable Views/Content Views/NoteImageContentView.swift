//
//  NoteImageContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteImageContentView: UIView {

    enum Constants {
        static let slidshowHeight: CGFloat = 44.0
        static let horizontalPadding: CGFloat = 16.0
        static let verticalPadding: CGFloat = 10.0
    }

    // MARK: - UI
    var scanImageView: FixedWidthAspectFitImageView = {
        let imageView = FixedWidthAspectFitImageView()
        imageView.layer.borderColor = Asset.noteContentBorder.color.cgColor
        imageView.layer.borderWidth = 4.0
        imageView.layer.cornerRadius = 5.0
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = true
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    var previewSlideShow: PreviewSlideshowView = PreviewSlideshowView()

    // MARK: - Public Properties
    var onImageTap: ((CommentImageAnnoation) -> Void)?
    var onImageUpdated: (() -> Void)?

    // MARK: - Private Properties
    private var slideshowHeightConstraint: NSLayoutConstraint?
    private var bottomPaddingConstraint: NSLayoutConstraint?

    private var previousImagePath: String?
    private var hasUpdatedImages: Bool = false

    private var comments: [ThinkersComment] = []
    private var commentAnnotationViews: [UIView] = []
    private var tempAnnotation: UIView?

    // MARK: - UIView
    init() {
        super.init(frame: .zero)

        previewSlideShow.delegate = self
        setupUI()
        setupGestureRecognizer()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(scanImageView)
        scanImageView.addConstraintCenteringX()
        scanImageView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        scanImageView.addConstraintFromTop(10.0)

        addSubview(previewSlideShow)
        previewSlideShow.addConstraint(fromLeft: 0, toRight: 0)
        previewSlideShow.addConstraintFromViewBottom(scanImageView, distance: 10)

        bottomPaddingConstraint = previewSlideShow.addConstraintFromBottom(10.0)
        slideshowHeightConstraint = previewSlideShow.addConstraintHeight(Float(Constants.slidshowHeight))
    }

    private func setupGestureRecognizer() {
        let tapGestureReconizer = UITapGestureRecognizer(target: self, action: #selector(imageTapped))
        scanImageView.addGestureRecognizer(tapGestureReconizer)
    }

    func configureWithImagePaths(_ imageNames: [String]) {

        guard let firstImageName = imageNames.first else { return }

        // Below is for only updating cell dynamic height when images actually change
        hasUpdatedImages = (firstImageName != previousImagePath)
        previousImagePath = firstImageName

        if imageNames.count > 0 {
            scanImageView.setImage(withStorageName: firstImageName, completion: { [weak self] success in
                guard let self = self else { return }
                if success {
                    self.onImageUpdate()
                }
            })
            previewSlideShow.configureWith(imageNames)
        }

        if imageNames.count <= 1 {
            slideshowHeightConstraint?.constant = 0.0
            bottomPaddingConstraint?.constant = 0.0
        } else {
            slideshowHeightConstraint?.constant = Constants.slidshowHeight
            bottomPaddingConstraint?.constant = Constants.verticalPadding
        }
    }

    func addCommentAnnotations(_ comments: [ThinkersComment]) {
        self.comments = comments
        updateCommentAnnotations()
    }

    func addTempAnnotation(_ annotation: CommentImageAnnoation, withName name: String?, andUserImage imageURL: String?) {

        removeTempAnnotation()

        let tempAnnotationView = createAnnotationView(imageURL: imageURL, name: name)
        scanImageView.addSubview(tempAnnotationView)

        let imageSize = scanImageView.bounds.size

        let xPos = (imageSize.width / 100) * CGFloat(annotation.xPosition)
        let yPos = (imageSize.height / 100) * CGFloat(annotation.yPosition)

        tempAnnotationView.frame = CGRect(x: xPos, y: yPos, width: 30, height: 30)

        tempAnnotation = tempAnnotationView
    }

    func removeTempAnnotation() {
        tempAnnotation?.removeFromSuperview()
        tempAnnotation = nil
    }

    private func updateCommentAnnotations() {

        // Clear all previous annotations
        commentAnnotationViews.forEach({ $0.removeFromSuperview() })
        commentAnnotationViews.removeAll()

        let index = previewSlideShow.currentIndex

        for comment in comments {
            if let annotation = comment.imageAnnotation {

                if annotation.imageIndex == index {
                    // Add annotaiton
                    let view = createAnnotationView(imageURL: comment.authorImageURL, name: comment.authorName)
                    scanImageView.addSubview(view)

                    // Calculate correct x and y positions
                    let imageSize = scanImageView.bounds.size

                    let xPos = (imageSize.width / 100) * CGFloat(annotation.xPosition)
                    let yPos = (imageSize.height / 100) * CGFloat(annotation.yPosition)

                    view.frame = CGRect(x: xPos, y: yPos, width: 34, height: 34)

                    commentAnnotationViews.append(view)
                }
            }
        }
    }

    private func createAnnotationView(imageURL: String?, name: String?) -> UIView {

        let backgroundView = UIView()
        backgroundView.layer.shadowColor = UIColor.black.cgColor
        backgroundView.layer.shadowOffset = CGSize(width: 1, height: 1)
        backgroundView.layer.shadowRadius = 2.0
        backgroundView.layer.shadowOpacity = 0.5
        backgroundView.layer.cornerRadius = 16

        let borderView = UIView()
        borderView.backgroundColor = .systemOrange
        borderView.layer.cornerRadius = 16
        borderView.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner]
        borderView.clipsToBounds = true

        let userImageView = UserImageView()
        userImageView.configure(imageURL: imageURL, userName: name)

        backgroundView.addSubview(borderView)
        borderView.frame = CGRect(x: 0, y: 0, width: 34, height: 34)

        backgroundView.addSubview(userImageView)
        userImageView.frame = CGRect(x: 2, y: 2, width: 30, height: 30)

        return backgroundView
    }

    // MARK: - Handlers
    @objc func imageTapped(sender: UITapGestureRecognizer) {
        let point = sender.location(in: scanImageView)

        let imageSize = scanImageView.bounds.size
        let xPoint = (point.x / imageSize.width) * 100
        let yPoint = (point.y / imageSize.height) * 100

        let currentIndex = previewSlideShow.currentIndex

        let annotation = CommentImageAnnoation(imageIndex: currentIndex, xPosition: Double(xPoint), yPosition: Double(yPoint))

        onImageTap?(annotation)
    }

    @objc func onImageUpdate() {
        if self.hasUpdatedImages { self.onImageUpdated?() }
    }
}

// MARK: - PreviewSlideshowViewDelegate
extension NoteImageContentView: PreviewSlideshowViewDelegate {
    func previewSlideshow(_ previewSlideshow: PreviewSlideshowView, didSelectImage image: String) {
        scanImageView.setImage(withStorageName: image)
        updateCommentAnnotations()
    }
}
