//
//  GuideHeaderTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class GuideHeaderTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    let headerImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.backgroundColor = .secondarySystemBackground
        imageView.layer.cornerRadius = 10
        imageView.clipsToBounds = true
        return imageView
    }()

    // MARK: - Initializers
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none

        addSubview(headerImageView)
        headerImageView.addConstraintFromTop(8, toBottom: 8)
        headerImageView.addConstraint(fromLeft: 16, toRight: 16)
    }
}
