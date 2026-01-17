//
//  NoteLocationView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteLocationView: UIView {

    // MARK: - UI
    var locationPinImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = Asset.locationPin.image
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        return imageView
    }()

    var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.textColor = .secondaryLabel
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(locationPinImageView)
        locationPinImageView.addConstraintFromLeft(16)
        locationPinImageView.addConstraintHeight(20)
        locationPinImageView.addConstraintWidth(20)
        locationPinImageView.addConstraintFromTop(2, toBottom: 2)

        addSubview(nameLabel)
        nameLabel.addConstraintCenteringY()
        nameLabel.addConstraintFromViewRight(locationPinImageView, distance: 4)
        nameLabel.addConstraintFromRight(16)
    }

    // MARK: - Public Methods
    func configure(withThinkersLocation location: ThinkersLocation) {
        nameLabel.text = location.title
    }
}
