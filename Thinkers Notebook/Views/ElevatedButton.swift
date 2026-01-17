//
//  ElevatedButton.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ElevatedButton: UIButton {

    // MARK: - UI
    lazy var shadowView: UIView = {
        let view = UIView()
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 0)
        view.layer.shadowRadius = 3
        view.layer.shadowOpacity = 0.2
        view.layer.cornerRadius = 8
        view.clipsToBounds = false
        view.backgroundColor = Asset.elevatedButtonBackground.color
        view.isUserInteractionEnabled = false
        return view
    }()

    lazy var shadowView2: UIView = {
        let view = UIView()
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 3)
        view.layer.shadowRadius = 10
        view.layer.shadowOpacity = 0.2
        view.clipsToBounds = false
        view.layer.cornerRadius = 8
        view.isUserInteractionEnabled = false
        return view
    }()

    // MARK: - UIButton
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
    }

    // MARK: - Private Methods
    private func setupUI() {
        clipsToBounds = false

        insertSubview(shadowView2, at: 0)
        shadowView2.addConstraintFill()

        insertSubview(shadowView, at: 0)
        shadowView.addConstraintFill()
    }
}
