//
//  NoteLastChangeView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteLastChangeView: UIView {

    // MARK: - UI
    var noteTypeIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        return imageView
    }()

    var lastModifiedLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.textColor = .secondaryLabel
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(noteTypeIconImageView)
        noteTypeIconImageView.addConstraintHeight(20)
        noteTypeIconImageView.addConstraintWidth(20)
        noteTypeIconImageView.addConstraintFromLeft(16.0)
        noteTypeIconImageView.addConstraintFromTop(2, toBottom: 2)

        addSubview(lastModifiedLabel)
        lastModifiedLabel.addConstraintCenteringY()
        lastModifiedLabel.addConstraintFromViewRight(noteTypeIconImageView, distance: 4.0)
        lastModifiedLabel.addConstraintFromRight(16.0)
    }

    // MARK: - Public Methods
    func configure(withNote note: ThinkersNote) {
        noteTypeIconImageView.image = note.noteType.icon()
        lastModifiedLabel.text = "Last Change: \(note.lastModified.noteDateTimeDisplay)"
    }
}
