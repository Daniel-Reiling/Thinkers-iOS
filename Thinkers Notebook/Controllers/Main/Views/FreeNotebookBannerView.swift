//
//  FreeNotebookBannerView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 12/19/22.
//  Copyright © 2022 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FreeNotebookBannerView: UIView {

    // MARK: - UI
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Get a Free THINKERS Notebook"
        label.textColor = .systemBackground
        label.font = UIFont.preferredFont(for: .footnote, weight: .bold)
        label.textAlignment = .center
        return label
    }()

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        backgroundColor = .label

        let stackView = UIStackView(arrangedSubviews: [titleLabel])
        stackView.axis = .horizontal

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.alignment = .center

        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10)
        ])
    }
}
