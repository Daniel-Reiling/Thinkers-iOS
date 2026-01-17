//
//  PersonInfoTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class PersonInfoTableViewCell: UITableViewCell {

    static let reuseIdentifier = "PersonInfoTableViewCellID"

    enum Constants {
        static let imageSize: CGFloat = 56.0
    }

    // MARK: - Public Properties
    var imageButtonHandler: (() -> Void)?

    // MARK: - Public Properties
    let personImageView: ProfileEditImageView = {
        let imageView = ProfileEditImageView()
        imageView.layer.cornerRadius = Constants.imageSize / 2
        imageView.clipsToBounds = true
        imageView.backgroundColor = .secondarySystemBackground
        imageView.isUserInteractionEnabled = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    let personNameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupImageTapGesture()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none
        accessoryType = .disclosureIndicator

        contentView.addSubview(personImageView)
        contentView.addSubview(personNameLabel)

        personImageView.addConstraintCenteringY()
        personImageView.addConstraint(CGSize(width: Constants.imageSize, height: Constants.imageSize))
        personImageView.addConstraintFromLeft(20.0)

        personNameLabel.addConstraintCenteringY()
        personNameLabel.addConstraintFromViewRight(personImageView, distance: 20.0)
        personNameLabel.addConstraintFromRight(20.0)
    }

    private func setupImageTapGesture() {
        let imageTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(onImageTap))
        personImageView.addGestureRecognizer(imageTapGestureRecognizer)
    }

    @objc func onImageTap() {
        imageButtonHandler?()
    }
}
