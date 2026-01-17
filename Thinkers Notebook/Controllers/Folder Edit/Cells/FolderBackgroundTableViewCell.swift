//
//  FolderBackgroundTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FolderBackgroundTableViewCell: UITableViewCell {

    static let reuseIdentifier = "FolderBackgroundTableViewCellID"

    // MARK: - Public Properties
    var onImageTap: (() -> Void)? {
        didSet {
            backgroundImageView.onImageChagneTap = onImageTap
        }
    }

    var backgroundImageView: BackgroundImageView = {
        let imageView = BackgroundImageView(frame: CGRect.zero)
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        contentView.addSubview(backgroundImageView)
        backgroundImageView.addConstraintFromTop(0.0, toBottom: 0.0)
        backgroundImageView.addConstraint(fromLeft: 0.0, toRight: 0.0)
    }
}
