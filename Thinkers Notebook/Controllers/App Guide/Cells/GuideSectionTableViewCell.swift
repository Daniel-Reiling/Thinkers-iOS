//
//  GuideSectionTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher

class GuideSectionTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    let sectionImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.tintColor = .label
        imageView.backgroundColor = .secondarySystemBackground
        imageView.layer.cornerRadius = 10
        imageView.clipsToBounds = true
        return imageView
    }()

    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .body, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    // MARK: - Initializers
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(withGuideSection section: GuideSection) {
        sectionImageView.image = section.image
        titleLabel.text = section.title
        descriptionLabel.text = section.description

        if let imageURL = section.imageURL {
            if let resource = URL(string: imageURL) {
                sectionImageView.kf.setImage(with: resource, options: [.transition(ImageTransition.fade(0.3))])
            }
        }
    }

    // MARK: - Private Methods
    private func setupUI() {
        accessoryType = .disclosureIndicator

        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 100)
        ])

        addSubview(sectionImageView)
        sectionImageView.addConstraintHeight(90)
        sectionImageView.addConstraintWidth(90)
        sectionImageView.addConstraintCenteringY()
        sectionImageView.addConstraintFromLeft(16)

        let stackView = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel])
        stackView.axis = .vertical
        stackView.spacing = 4

        addSubview(stackView)
        stackView.addConstraintFromTop(10, toBottom: 10)
        stackView.addConstraintFromViewRight(sectionImageView, distance: 16)
        stackView.addConstraintFromRight(40)
    }
}
