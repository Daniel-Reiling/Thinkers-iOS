//
//  TranscribedTextToggleView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class TranscribedTextToggleView: UIView {

    // MARK: - UI
    var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(systemName: "captions.bubble")
        imageView.tintColor = .tertiaryLabel
        return imageView
    }()

    var label: UILabel = {
        let label = UILabel()
        label.text = "Searchable Text"
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        return label
    }()

    var expandedArrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.tintColor = .tertiaryLabel
        return imageView
    }()

    // MARK: - Public Properties
    var onToggled: (() -> Void)?

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
        setupTagGestureRecognizer()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func setIsExpanded(_ expanded: Bool) {
        expandedArrowImageView.image = expanded ? UIImage(systemName: "chevron.down") : UIImage(systemName: "chevron.right")
    }

    // MARK: - Private Methods
    private func setupUI() {

        addConstraintHeight(44)

        addSubview(imageView)
        imageView.addConstraintHeight(30)
        imageView.addConstraintWidth(30)
        imageView.addConstraintCenteringY()
        imageView.addConstraintFromLeft(16)

        addSubview(expandedArrowImageView)
        expandedArrowImageView.addConstraintHeight(20)
        expandedArrowImageView.addConstraintWidth(20)
        expandedArrowImageView.addConstraintCenteringY()
        expandedArrowImageView.addConstraintFromRight(16)

        addSubview(label)
        label.addConstraintFromViewRight(imageView, distance: 16)
        label.addConstraintFromViewLeft(expandedArrowImageView, distance: 16)
        label.addConstraintCenteringY()
    }

    private func setupTagGestureRecognizer() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(onTap))
        addGestureRecognizer(tapGesture)
    }

    @objc func onTap() {
        onToggled?()
    }
}
