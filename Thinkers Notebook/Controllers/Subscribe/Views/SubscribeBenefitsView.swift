//
//  SubscribeBenefitsView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 02/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class SubscribeBenefitsView: UIView {
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.numberOfLines = 0
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .subheadline, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    // MARK: - Initializers
    init(title: String, description: String, assetName: String) {
        super.init(frame: .zero)

        imageView.image = UIImage(systemName: assetName)
        titleLabel.text = title
        descriptionLabel.text = description

        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Privae Methods
    private func setupUI() {
        addSubview(imageView)
        imageView.addConstraintHeight(50)
        imageView.addConstraintWidth(50)
        imageView.addConstraintFromLeft(16)
        imageView.addConstraintCenteringY()

        let stackView = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel])
        stackView.axis = .vertical
        stackView.spacing = 6

        addSubview(stackView)
        stackView.addConstraintFromViewRight(imageView, distance: 16)
        stackView.addConstraintFromRight(16)
        stackView.addConstraintFromTop(0, toBottom: 0)
    }
}
