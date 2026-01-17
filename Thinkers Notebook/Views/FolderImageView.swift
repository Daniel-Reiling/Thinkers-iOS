//
//  FolderImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit
import Kingfisher

class FolderImageView: BaseKingfisherImageView {
    
    enum FolderOverlay: String {
        case colorPrivate = "folder_overlay_color_private"
        case colorPublic = "folder_overlay_color_public"
        case imagePrivate = "folder_overlay_image_private"
        case imagePublic = "folder_overlay_image_public"
    }

    private var maskImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: Asset.folderMask.name)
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
    private var imageURL: String?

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

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = UIColor.systemGray
        contentMode = .scaleAspectFill

        addSubview(overlayImageView)
        overlayImageView.addConstraintFill()

        addSubview(mainImageView)
        mainImageView.addConstraintFromTop(30, toBottom: 20)
        mainImageView.addConstraint(fromLeft: 20, toRight: 20)
        mainImageView.isHidden = true
    }

    private func updateView() {
        overlayImageView.frame = bounds
        maskImageView.frame = bounds

        if maskImageView.image != nil {
            maskImageView.frame = bounds
            mask = maskImageView
        }
    }
}

// MARK: - Public Interface
extension FolderImageView {

    func configure(withFolder folder: ThinkersFolder, downsizing: Bool = true) {

        reset()
        imageURL = nil

        if let urlString = folder.backgroundImageURL, let url = URL(string: urlString) {

            self.imageURL = urlString

            var options: [KingfisherOptionsInfoItem] = [
                .transition(.fade(0.2))
            ]

            if downsizing {
                options.append(.scaleFactor(UIScreen.main.scale))
                options.append(.processor(DownsamplingImageProcessor(size: CGSize(width: 200, height: 200))))
            }

            kf.setImage(with: url, options: options, completionHandler: { [weak self] result in
                guard let self = self else { return }
                switch result {
                case .failure:
                    break
                case .success:

                    // Check to make sure the url has not changed
                    if self.imageURL != urlString {
                        self.image = nil
                    }
                }
            })
            overlayImageView.image = folder.isShared ? UIImage(named: FolderOverlay.imagePublic.rawValue) : UIImage(named: FolderOverlay.imagePrivate.rawValue)
        } else if let color = folder.backgroundColor {
            self.backgroundColor = color.uiColor()
            overlayImageView.image = folder.isShared ? UIImage(named: FolderOverlay.colorPublic.rawValue) : UIImage(named: FolderOverlay.colorPrivate.rawValue)
        }
    }

    func configureAsMainFolderImage() {
        reset()
        backgroundColor = FolderColor.mainFolderColor
        mainImageView.isHidden = false
        image = nil
    }

    func reset() {
        cancelAndReset()
        backgroundColor = .systemGray
        overlayImageView.image = UIImage(named: FolderOverlay.colorPrivate.rawValue)
        mainImageView.isHidden = true
    }
}
