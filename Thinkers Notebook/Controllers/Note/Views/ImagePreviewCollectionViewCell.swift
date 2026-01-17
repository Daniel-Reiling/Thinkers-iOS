//
//  ImagePreviewCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/7/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ImagePreviewCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - UI
    var imageView: BaseKingfisherImageView = {
        let imageView = BaseKingfisherImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    // MARK: - UITableViewCell
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        addSubview(imageView)
        imageView.addConstraintFill()
    }

    // MARK: - Public Methods
    func setSelected(_ value: Bool) {
        if value {
            layer.borderColor = UIColor.primaryColor.cgColor
            layer.borderWidth = 2.0
        } else {
            layer.borderColor = Asset.noteContentBorder.color.cgColor
            layer.borderWidth = 2.0
        }
    }
}
