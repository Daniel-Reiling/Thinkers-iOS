//
//  NotificationPromptTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/20/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NotificationPromptTableViewCell: UITableViewCell, Reusable {

    // MARK: - Public Properties
    var onSelected: (() -> Void)?

    // MARK: - UI
    var enableButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("Enable push notifications", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemOrange
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .semibold)
        button.layer.cornerRadius = 6
        button.clipsToBounds = true
        return button
    }()

    var descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "Get alerts for new comments."
        label.textAlignment = .center
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
        enableButton.addTarget(self, action: #selector(onEnable), for: .touchUpInside)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none

        addSubview(enableButton)
        enableButton.addConstraint(fromLeft: 16, toRight: 16)
        enableButton.addConstraintHeight(50)
        enableButton.addConstraintFromTop(20)

        addSubview(descriptionLabel)
        descriptionLabel.addConstraint(fromLeft: 16, toRight: 16)
        descriptionLabel.addConstraintFromBottom(20)
        descriptionLabel.addConstraintFromViewBottom(enableButton, distance: 10)
    }

    // MARK: - Handlers
    @objc func onEnable() {
        onSelected?()
    }

}
