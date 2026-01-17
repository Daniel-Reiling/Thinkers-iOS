//
//  SimpleTextCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class SimpleTextCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - UI
    var label: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.textAlignment = .center
        label.minimumScaleFactor = 0.5
        return label
    }()

    // MARK: - UICollectionViewCell
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        contentView.addSubview(label)
        label.addConstraintFill()
    }
}
