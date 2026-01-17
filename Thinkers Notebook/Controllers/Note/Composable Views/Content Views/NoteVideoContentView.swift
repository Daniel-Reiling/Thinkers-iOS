//
//  NoteVideoContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteVideoContentView: UIView {
    
    enum Constants {
        static let playButtonSize: Float = 80.0
    }

    // MARK: - UI
    var videoImageView: BaseKingfisherImageView = {
        let imageView = BaseKingfisherImageView()
        imageView.layer.borderColor = Asset.noteContentBorder.color.cgColor
        imageView.layer.borderWidth = 4.0
        imageView.layer.cornerRadius = 5.0
        imageView.clipsToBounds = true
        imageView.isUserInteractionEnabled = true
        imageView.contentMode = .scaleAspectFill

        let playButton = UIImageView(image: UIImage(named: Asset.videoPlayButton.name))
        playButton.contentMode = .scaleAspectFill
        playButton.isUserInteractionEnabled = false

        imageView.addSubview(playButton)
        playButton.addConstraintCenteringXY()
        playButton.addConstraintHeight(Constants.playButtonSize)
        playButton.addConstraintWidth(Constants.playButtonSize)

        return imageView
    }()

    // MARK: - Public Properties
    var onImageTap: (() -> Void)?

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
        setupGestureRecognizer()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        addSubview(videoImageView)
        videoImageView.addConstraintFromTop(10.0, toBottom: 10.0)
        videoImageView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        videoImageView.addConstraintHeight(500.0)
    }

    private func setupGestureRecognizer() {
        let tapGestureReconizer = UITapGestureRecognizer(target: self, action: #selector(imageTapped))
        videoImageView.addGestureRecognizer(tapGestureReconizer)
    }

    // MARK: - Public Methods
    func configure(withThumbnailName name: String?) {
        guard let name = name else { return }
        videoImageView.setImage(withStorageName: name, downsampling: .large, transition: .fade)
    }

    // MARK: - Handlers
    @objc func imageTapped() {
        onImageTap?()
    }
}
