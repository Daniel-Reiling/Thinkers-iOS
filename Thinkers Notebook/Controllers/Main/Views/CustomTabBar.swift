//
//  CustomTabBar.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 11/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class CustomTabBar: UITabBar {

    private var blurMaskView = TabBarMaskView()
    private var outlineView = TabBarOutlineView()
    private var blurBackgroundView: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        return blurView
    }()

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }

    // MARK: - UITabBar
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard !clipsToBounds && !isHidden && alpha > 0 else { return nil }
        for member in subviews.reversed() {
            let subPoint = member.convert(point, from: self)
            guard let result = member.hitTest(subPoint, with: event) else { continue }
            return result
        }
        return nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        blurBackgroundView.frame = CGRect(x: 0, y: -50, width: frame.width, height: (frame.height + 50.0))
        outlineView.frame = CGRect(x: 0, y: 0, width: frame.width, height: frame.height)
        blurMaskView.frame = CGRect(x: 0, y: 0, width: frame.width, height: frame.height)
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .clear
        barTintColor = .clear
        backgroundImage = UIImage()
        shadowImage = UIImage()

        self.mask = blurMaskView
        addSubview(blurBackgroundView)
        addSubview(outlineView)
    }

}
