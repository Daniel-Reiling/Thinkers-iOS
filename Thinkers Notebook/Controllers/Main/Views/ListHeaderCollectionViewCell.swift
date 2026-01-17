//
//  ListHeaderCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ListHeaderCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - UI
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .title2, weight: .bold)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        return label
    }()

    private lazy var optionalButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("New", for: .normal)
        button.setTitleColor(.primaryColor, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .subheadline, weight: .semibold)
        button.addTarget(self, action: #selector(onButtonTap), for: .touchUpInside)
        return button
    }()

    private let separator: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
    }()

    // MARK: - Public Properties
    var buttonHandler: (() -> Void)?

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(title: String, buttonTitle: String?, withSeperator seperator: Bool = false) {
        titleLabel.text = title

        if let buttonTitle = buttonTitle {
            optionalButton.isHidden = false
            optionalButton.setTitle(buttonTitle, for: .normal)
        } else {
            optionalButton.isHidden = true
        }
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .secondarySystemBackground

        let stackView = UIStackView(arrangedSubviews: [titleLabel, optionalButton])
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing

        contentView.addSubview(stackView)
        stackView.addConstraint(fromLeft: 20, toRight: 20)
        stackView.addConstraintFromBottom(10)

        contentView.addSubview(separator)
        separator.addConstraint(fromLeft: 0, toRight: 0)
        separator.addConstraintFromBottom(0)
        separator.addConstraintHeight(0.5)
    }

    // MARK: - Handlers
    @objc func onButtonTap() {
        buttonHandler?()
    }
}
