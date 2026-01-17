//
//  CompactFolderImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/20/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class CompactFolderImageView: UIImageView {

    enum FolderOverlay: String {
        case colorPrivate = "folder_compact_overlay_color_private"
        case colorPublic = "folder_compact_overlay_color_public"
        case imagePrivate = "folder_compact_overlay_image_private"
        case imagePublic = "folder_compact_overlay_image_public"
    }

    private var maskImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: Asset.folderCompactMask.name)
        return imageView
    }()

    private var overlayImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: FolderOverlay.colorPrivate.rawValue)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private var mainImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = Asset.bulbLogo.image
        imageView.tintColor = UIColor.black.withAlphaComponent(0.4)
        return imageView
    }()

    // MARK: - Private Properties
    private var mainLogoHeightConstraint: NSLayoutConstraint?
    private var mainLogoWidthConstraint: NSLayoutConstraint?

    // MARK: - Initializers
    init() {
        super.init(frame: CGRect.zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    // MARK: - UIImageView
    override func layoutSubviews() {
        super.layoutSubviews()
        updateView()
    }

    override var intrinsicContentSize: CGSize {
        CGSize.zero
    }

    // MARK: - Public Methods
    func configure(withFolder folder: ThinkersFolder) {
        reset()
        overlayImageView.image = folder.isShared ? UIImage(named: FolderOverlay.colorPublic.rawValue) : UIImage(named: FolderOverlay.colorPrivate.rawValue)
        if let backgroundURL = folder.backgroundImageURL {
            if let url = URL(string: backgroundURL) {
                kf.setImage(with: url)
            }
        } else if let  color = folder.backgroundColor {
            backgroundColor = color.uiColor()
        }
    }

    func configureAsMainFolderImage() {
        image = nil
        backgroundColor = FolderColor.mainFolderColor
        mainImageView.isHidden = false
    }

    func configureAsMainTinyFolderImage() {
        image = nil
        backgroundColor = FolderColor.mainFolderColor
        mainImageView.isHidden = false
        mainLogoHeightConstraint?.constant = 16
        mainLogoWidthConstraint?.constant = 16
    }

    func reset() {
        image = nil
        backgroundColor = .systemGray
        mainImageView.isHidden = true
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = UIColor.systemGray
        contentMode = .scaleAspectFill

        addSubview(overlayImageView)
        NSLayoutConstraint.activate([
            overlayImageView.topAnchor.constraint(equalTo: topAnchor),
            overlayImageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            overlayImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            overlayImageView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        addSubview(mainImageView)
        mainLogoHeightConstraint = mainImageView.addConstraintHeight(20)
        mainLogoWidthConstraint = mainImageView.addConstraintWidth(20)
        mainImageView.addConstraintCenteringXY()
        mainImageView.isHidden = true
    }

    private func updateView() {
        if maskImageView.image != nil {
            maskImageView.frame = bounds
            mask = maskImageView
        }
    }
}
