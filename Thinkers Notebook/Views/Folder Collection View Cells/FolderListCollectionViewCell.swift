//
//  FolderListCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import SwipeCellKit

class FolderListCollectionViewCell: SwipeCollectionViewCell, Reusable {

    // MARK: - UI
    let compactFolderImageView = CompactFolderImageView()

    let nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    let countLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    var accessoryView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .secondaryLabel
        return imageView
    }()

    let separator: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
    }()

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    // MARK: - Public Methods
    func configure(withFolder folder: ThinkersFolder) {
        nameLabel.text = folder.name
        countLabel.text = "\(folder.itemCount ?? 0) items"
        compactFolderImageView.configure(withFolder: folder)
    }

    func configureAsMainFolder(_ itemCount: Int) {
        reset()
        nameLabel.text = GlobalConstants.MainFolderInformation.name
        countLabel.text = "\(itemCount)"
        compactFolderImageView.configureAsMainFolderImage()
    }

    // MARK: - Private Methods
    private func setupUI() {
        contentView.addSubview(compactFolderImageView)
        compactFolderImageView.addConstraintCenteringY()
        compactFolderImageView.addConstraintFromLeft(20)
        compactFolderImageView.addConstraintWidth(40)
        compactFolderImageView.addConstraintHeight(40)

        let stackView = UIStackView(arrangedSubviews: [nameLabel, countLabel])
        stackView.axis = .vertical
        stackView.distribution = .fillEqually

        contentView.addSubview(stackView)
        stackView.addConstraintFromViewRight(compactFolderImageView, distance: 10)
        stackView.addConstraintFromRight(40)
        stackView.addConstraintHeight(40)
        stackView.addConstraintCenteringY()

        contentView.addSubview(accessoryView)
        accessoryView.addConstraintFromRight(20)
        accessoryView.addConstraintCenteringY()
        accessoryView.addConstraintHeight(20)
        accessoryView.addConstraintWidth(20)

        contentView.addSubview(separator)
        separator.addConstraintFromLeft(20)
        separator.addConstraintFromRight(0)
        separator.addConstraintFromBottom(0)
        separator.addConstraintHeight(0.5)
    }

    private func reset() {
        nameLabel.text = nil
        countLabel.text = nil
        compactFolderImageView.reset()
    }
}
