//
//  ContextPreviewViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/15/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ContextPreviewViewController: UIViewController {

    // MARK: - UI
    private let imageView = BaseKingfisherImageView()

    // MARK: - Initializers
    init(forItem item: FolderDisplayable, image: UIImage?) {
        super.init(nibName: nil, bundle: nil)

        if let image = image {
            imageView.clipsToBounds = true
            imageView.contentMode = .scaleAspectFill
            imageView.image = image
            preferredContentSize = image.size
        } else if let note = item as? ThinkersNote {
            setup(with: note)
        } else if let folder = item as? ThinkersFolder {
            setup(with: folder)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("No storyboards here..")
    }

    // MARK: - UIViewController
    override func loadView() {
        view = imageView
    }

    // MARK: - Private Methods
    private func setup(with note: ThinkersNote) {
        if let imageName = note.imageThumbnailPath {
            imageView.setImage(withStorageName: imageName)
        }
    }

    private func setup(with folder: ThinkersFolder) {
        if let imageURL = folder.backgroundImageURL, let url = URL(string: imageURL) {
            imageView.kf.setImage(with: url)
        } else if let color = folder.backgroundColor {
            imageView.backgroundColor = color.uiColor()
        }
    }
}
