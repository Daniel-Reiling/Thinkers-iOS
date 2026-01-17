//
//  NoteLinkView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteLinkView: UIView {

    // MARK: - Public Properties
    var linkButtonHandler: (() -> Void)?

    // MARK: - UI
    var linkButton: ShareableLinkButton = {
        let button = ShareableLinkButton(type: .system)
        button.setBlurred(false)
        button.setTitle(Strings.Note.openSharedNote, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        button.titleEdgeInsets = UIEdgeInsets(top: 0.0, left: 10.0, bottom: 0.0, right: 10.0)
        button.clipsToBounds = true
        return button
    }()

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        linkButton.addTarget(self, action: #selector(onLink), for: .touchUpInside)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(withURL url: String) {
        linkButton.titleLabel?.text = url
        linkButton.setTitle(url, for: .normal)
    }

    // MARK: - Private Methods
    private func setupUI() {
        let stackView = UIStackView(arrangedSubviews: [linkButton])
        stackView.axis = .vertical
        stackView.alignment = .leading

        addSubview(stackView)
        stackView.addConstraintFromTop(4, toBottom: 4)
        stackView.addConstraint(fromLeft: 16, toRight: 16)
    }

    // MARK: - Handlers
    @objc func onLink() {
        linkButtonHandler?()
    }
}
