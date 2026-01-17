//
//  ColorPickerCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/11/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

class ColorPickerCollectionViewCell: UICollectionViewCell {
    
    static let reuseIdentifier = "ColorPickerCollectionViewCell"

    // MARK: - UI
    private var imageView = UIImageView()
    private var isChosen = false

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

        layer.cornerRadius = self.bounds.width / 2
        clipsToBounds = true
    }

    // MARK: - Private Methods
    private func setupUI() {
        layer.cornerRadius = self.bounds.width / 2
        layer.borderColor = UIColor.white.cgColor

        imageView.contentMode = .center
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .white

        addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor)
        ])
    }

    // MARK: - Public Methods
    func set(isChosen: Bool) {
        imageView.backgroundColor = nil
        layer.borderWidth = isChosen ? 2.0 : 0.0
        imageView.contentMode = .center
        imageView.tintColor = .white
        imageView.image = isChosen ? UIImage(systemSymbol: .checkmark) : nil
        setNeedsDisplay()
    }

    func setCancelButton() {
        layer.borderWidth = 2.0
        backgroundColor = .black
        imageView.image = UIImage(systemSymbol: .multiply)
        setNeedsDisplay()
    }
}
