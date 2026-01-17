//
//  NoteListCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import SwipeCellKit

class NoteListCollectionViewCell: SwipeCollectionViewCell, Reusable {

    // MARK: - UI
    let compactNoteImageView = CompactNoteImageView()

    let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .label
        return label
    }()

    let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        return label
    }()

    var accessoryView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .secondaryLabel
        return imageView
    }()

    let separator: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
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
    func configure(withNote note: ThinkersNote) {
        nameLabel.text = note.name
        dateLabel.text = note.created.noteDateDisplay
        compactNoteImageView.configure(withNote: note)
    }

    // MARK: - Private Methods
    private func setupUI() {
        contentView.addSubview(compactNoteImageView)
        compactNoteImageView.addConstraintCenteringY()
        compactNoteImageView.addConstraintFromLeft(20)
        compactNoteImageView.addConstraintWidth(40)
        compactNoteImageView.addConstraintHeight(40)

        let stackView = UIStackView(arrangedSubviews: [nameLabel, dateLabel])
        stackView.axis = .vertical
        stackView.distribution = .fillEqually

        contentView.addSubview(stackView)
        stackView.addConstraintFromViewRight(compactNoteImageView, distance: 10)
        stackView.addConstraintFromRight(40)
        stackView.addConstraintHeight(40)
        stackView.addConstraintCenteringY()

        contentView.addSubview(accessoryView)
        accessoryView.addConstraintFromRight(20)
        accessoryView.addConstraintCenteringY()
        accessoryView.addConstraintHeight(20)
        accessoryView.addConstraintWidth(20)

        contentView.addSubview(separator)
        separator.addConstraintFromLeft(20)
        separator.addConstraintFromRight(0)
        separator.addConstraintFromBottom(0)
        separator.addConstraintHeight(0.5)
    }
}
