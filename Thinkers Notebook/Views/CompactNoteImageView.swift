//
//  CompactNoteImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class CompactNoteImageView: BaseKingfisherImageView {

    // MARK: - Private Properties
    private let noteTypeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 3
        imageView.clipsToBounds = true
        return imageView
    }()

    // MARK: - Initializers
    init() {
        super.init(frame: CGRect.zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    // MARK: - Public Methods
    func configure(withNote note: ThinkersNote) {
        reset()

        if let imageName = note.imageThumbnailPath {
            setImage(withStorageName: imageName, downsampling: .small, transition: .fade)
        }

        if note.noteType == .audioNote {
            image = Asset.audioWave.image
            tintColor = .systemOrange
        }

        noteTypeImageView.image = note.noteType.badge()
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .clear
        contentMode = .scaleAspectFill

        layer.cornerRadius = 3
        clipsToBounds = true
        
        addSubview(noteTypeImageView)
        noteTypeImageView.addConstraintFromRight(1)
        noteTypeImageView.addConstraintFromBottom(1)
        noteTypeImageView.addConstraintWidth(30)
        noteTypeImageView.addConstraintHeight(30)
    }

    private func reset() {
        kf.cancelDownloadTask()
        image = nil
        backgroundColor = .systemGray
    }

}
