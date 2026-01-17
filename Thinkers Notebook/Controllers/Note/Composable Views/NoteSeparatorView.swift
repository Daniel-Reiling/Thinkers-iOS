//
//  NoteSeparatorView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteSeparatorView: UIView {

    enum Constants {
        static let seperatorHeight: Float = 2.0
    }

    // MARK: - UI
    var seperatorView: UIView = {
        let view = UIView()
        view.backgroundColor = Asset.noteContentBorder.color
        view.layer.cornerRadius = CGFloat(Constants.seperatorHeight) / 2
        view.clipsToBounds = true
        return view
    }()

    // MARK: - Private Properties
    private var spacing: CGFloat?

    // MARK: - UIView
    init(spacing: CGFloat? = nil) {
        self.spacing = spacing
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        let verticalSpacing = self.spacing ?? 0

        addSubview(seperatorView)
        seperatorView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        seperatorView.addConstraintFromTop(Float(verticalSpacing), toBottom: Float(verticalSpacing))
        seperatorView.addConstraintHeight(Constants.seperatorHeight)
    }
}
