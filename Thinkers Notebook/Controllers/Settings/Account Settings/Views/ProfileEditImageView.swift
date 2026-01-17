//
//  ProfileEditImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ProfileEditImageView: UserImageView {

    let editLabel: UILabel = {
        let label = UILabel()
        label.text = "Edit"
        label.font = UIFont.systemFont(ofSize: 11.0, weight: .medium)
        label.textAlignment = .center
        label.textColor = .white
        label.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Initializers
    init() {
        super.init()
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(editLabel)

        editLabel.addConstraint(fromLeft: 0.0, toRight: 0.0)
        editLabel.addConstraintFromBottom(0.0)
        editLabel.addConstraintHeight(20.0)
    }
}
