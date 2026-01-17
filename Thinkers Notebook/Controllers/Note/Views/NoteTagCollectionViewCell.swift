//
//  NoteTagCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteTagCollectionViewCell: UICollectionViewCell {

    static let reuseIdentifier = "NoteTagCollectionViewCellID"

    // MARK: - UI
    var tagLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15.0, weight: .medium)
        label.textColor = UIColor(named: Asset.tagTextColor.name)
        label.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.3)
        label.textAlignment = .center
        label.layer.cornerRadius = 5.0
        label.clipsToBounds = true
        return label
    }()

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    // MARK: - Public Methods
    func displayUserTags() {
        tagLabel.textColor = (traitCollection.userInterfaceStyle == .light) ? UIColor(named: Asset.tagTextColor.name) : .white
        tagLabel.backgroundColor = (traitCollection.userInterfaceStyle == .light) ? UIColor.systemOrange.withAlphaComponent(0.3) : .systemOrange
    }

    func displaySystemTags() {
        tagLabel.textColor = .white
        tagLabel.backgroundColor = .secondaryLabel
    }

    // MARK: - Private Methods
    private func setupUI() {
        addSubview(tagLabel)
        tagLabel.addConstraint(fromLeft: 0.0, toRight: 0.0)
        tagLabel.addConstraintFromTop(0.0, toBottom: 0.0)
    }
}
