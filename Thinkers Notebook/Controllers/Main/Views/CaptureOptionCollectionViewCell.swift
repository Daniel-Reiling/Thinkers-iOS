//
//  CaptureOptionCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/30/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class CaptureOptionCollectionViewCell: UICollectionViewCell {

    static let reuseIdentifier = "CaptureOptionCollectionViewCellID"

    // MARK: - UI
    var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12.0, weight: .semibold)
        label.textAlignment = .center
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

    // MARK: - Private Methods
    private func setupUI() {
        addSubview(titleLabel)
        titleLabel.addConstraintFromBottom(0.0)
        titleLabel.addConstraintHeight(12.0)
        titleLabel.addConstraint(fromLeft: 0.0, toRight: 0.0)

        addSubview(imageView)
        imageView.addConstraintFromViewTop(titleLabel, distance: 6.0)
        imageView.addConstraintFromTop(0.0)
        imageView.addConstraint(fromLeft: 0.0, toRight: 0.0)
    }

    // MARK: - Public Methods
    func configure(forNoteType noteType: NoteType) {

        titleLabel.text = noteType.title()

        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            guard let self = self else { return }
            
            let image = noteType.badge()
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.imageView.image = image
            }
        }
    }
}
