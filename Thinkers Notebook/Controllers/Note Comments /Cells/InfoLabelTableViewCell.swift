//
//  InfoLabelTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class InfoLabelTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    var infoLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.text = "Tap the image to leave a comment with an annotation"
        return label
    }()

    // MARK: - UIView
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

        addSubview(infoLabel)
        infoLabel.addConstraintFill()
    }
}
