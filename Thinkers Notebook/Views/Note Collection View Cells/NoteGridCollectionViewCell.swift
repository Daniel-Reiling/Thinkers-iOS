//
//  NoteCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher

class NoteGridCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - Private Properties
    let noteImageView: NoteImageView = {
        let noteImageView = NoteImageView()
        noteImageView.contentMode = .scaleAspectFill
        noteImageView.layer.cornerRadius = 5
        noteImageView.clipsToBounds = true
        noteImageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        noteImageView.setContentHuggingPriority(.defaultLow, for: .vertical)
        return noteImageView
    }()

    let nameLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 1
        label.font = UIFont.preferredFont(for: .footnote, weight: .semibold)
        label.adjustsFontForContentSizeCategory = true
        label.text = "folder name"
        label.textColor = .label
        label.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        label.setContentHuggingPriority(.defaultHigh, for: .vertical)
        return label
    }()

    let timeDisplayLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 1
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.adjustsFontForContentSizeCategory = true
        label.text = "count"
        label.textColor = .secondaryLabel
        label.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        label.setContentHuggingPriority(.defaultHigh, for: .vertical)
        return label
    }()

    // MARK: - Private Properties
    private var shouldSetImage: Bool = false

    // MARK: - UICollectionViewCell
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    override func prepareForReuse() {
        noteImageView.kf.cancelDownloadTask()
    }

    // MARK: - Public Methods
    func configure(withNote note: ThinkersNote) {
        nameLabel.text = note.name
        timeDisplayLabel.text = note.created.noteDateDisplay
        noteImageView.configure(withNote: note)
    }

    // MARK: - Private Methods
    private func setupUI() {
        
        let textStackView = UIStackView(arrangedSubviews: [nameLabel, timeDisplayLabel])
        textStackView.axis = .vertical
        textStackView.spacing = 1.0

        let stackview = UIStackView(arrangedSubviews: [noteImageView, textStackView])
        stackview.axis = .vertical
        stackview.spacing = 4.0

        contentView.addSubview(stackview)
        stackview.addConstraintFill()
    }
}
