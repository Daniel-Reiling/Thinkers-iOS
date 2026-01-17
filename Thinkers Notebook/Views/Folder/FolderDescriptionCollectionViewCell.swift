//
//  FolderDescriptionCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FolderDescriptionCollectionViewCell: UICollectionViewCell, Reusable {

    let descriptionTextView = UILabel()

    // MARK: - UICollectionViewCell
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    private func setupUI() {
        descriptionTextView.numberOfLines = 0
        descriptionTextView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(descriptionTextView)
        descriptionTextView.addConstraintFill()
    }
}

extension FolderDescriptionCollectionViewCell {
    func configure(withDiscription description: String?) {
        descriptionTextView.text = """
        THis is a test description so tha
        t I can test out hte lenghe and
        """
    }
}
