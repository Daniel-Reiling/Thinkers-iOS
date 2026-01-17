//
//  AnnouncementTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ActivityAnnouncementTableViewCell: UITableViewCell, Reusable {

    var thumbnailImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.frame = CGRect(x: 0, y: 0, width: 85.0, height: 85.0)
        imageView.backgroundColor = .secondarySystemBackground
        imageView.layer.cornerRadius = 5.0
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()

    var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .title3, weight: .semibold)
        label.numberOfLines = 1
        return label
    }()

    var subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        label.numberOfLines = 0
        return label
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
        accessoryType = .disclosureIndicator

        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 100)
        ])

        contentView.addSubview(thumbnailImageView)
        thumbnailImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            thumbnailImageView.heightAnchor.constraint(equalToConstant: 90),
            thumbnailImageView.widthAnchor.constraint(equalToConstant: 90),
            thumbnailImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            thumbnailImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])

        let stackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stackView.axis = .vertical

        // Add padding UIView for when the
        stackView.addArrangedSubview(UIView())

        contentView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: thumbnailImageView.trailingAnchor, constant: 10),
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10)
        ])
    }
}
