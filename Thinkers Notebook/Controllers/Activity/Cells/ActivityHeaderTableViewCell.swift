//
//  WhatsNewHeaderTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ActivityHeaderTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    var titleLabel: UILabel = {
        let label = UILabel()
        label.text = Strings.Activity.whatSNew
        label.font = UIFont.preferredFont(for: .title2, weight: .bold)
        return label
    }()

    lazy var actionButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(Strings.Activity.dismiss, for: .normal)
        button.setTitleColor(.secondaryLabel, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .regular)
        button.sizeToFit()
        button.addTarget(self, action: #selector(onAction), for: .touchUpInside)
        return button
    }()

    lazy var topSeparator: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
    }()

    // MARK: - Public Properties
    var buttonHandler: (() -> Void)?

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(_ title: String, buttonTitle: String?, buttonHandler: (() -> Void)?) {
        titleLabel.text = title
        actionButton.titleLabel?.text = buttonTitle
        actionButton.setTitle(buttonTitle, for: .normal)
        self.buttonHandler = buttonHandler
    }

    // MARK: - Private Methods
    private func setupUI() {

        selectionStyle = .none
        accessoryView = actionButton

        contentView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20)
        ])

        contentView.addSubview(topSeparator)
        topSeparator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topSeparator.heightAnchor.constraint(equalToConstant: 0.25),
            topSeparator.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            topSeparator.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            topSeparator.topAnchor.constraint(equalTo: contentView.topAnchor)
        ])
    }

    // MARK: - Handlers
    @objc func onAction() {
        buttonHandler?()
    }
}
