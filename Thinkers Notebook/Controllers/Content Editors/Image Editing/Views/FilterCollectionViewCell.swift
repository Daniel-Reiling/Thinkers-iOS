//
//  FilterCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FilterCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - UI
    var imageView = UIImageView()

    // MARK: - Private Properties
    private let selectedColor = UIColor.systemOrange.cgColor
    private let unselectedColor = Asset.noteContentBorder.color.cgColor

    // MARK: - Initializers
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

        imageView.backgroundColor = .systemFill
        imageView.contentMode = .scaleAspectFill

        layer.cornerRadius = 5.0
        layer.borderColor = unselectedColor
        layer.borderWidth = 3.0

        clipsToBounds = true
    }

    // MARK: - Public Methods
    func configure(withImage image: UIImage, isSelected: Bool) {
        imageView.image = image
        layer.borderColor = isSelected ? selectedColor : unselectedColor
    }
}
