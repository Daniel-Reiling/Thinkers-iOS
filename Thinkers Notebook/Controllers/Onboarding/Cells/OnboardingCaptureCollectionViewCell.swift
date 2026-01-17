//
//  OnboardingCaptureCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class OnboardingCaptureCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - UI
    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    lazy var shadowView: UIView = {
        let view = UIView()
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.layer.shadowRadius = 10
        view.layer.shadowOpacity = 0.2
        view.layer.cornerRadius = 35
        view.clipsToBounds = false
        view.backgroundColor = Asset.elevatedButtonBackground.color
        view.isUserInteractionEnabled = false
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

    override func layoutSubviews() {
        super.layoutSubviews()
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .clear

        contentView.addSubview(shadowView)
        shadowView.addConstraintFill()

        contentView.addSubview(imageView)
        imageView.addConstraintsFillWithInsets(UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20))
    }
}
