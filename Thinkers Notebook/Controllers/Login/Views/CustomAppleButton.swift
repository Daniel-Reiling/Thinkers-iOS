//
//  CustomAppleButton.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 03/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AuthenticationServices
import Foundation

final class CustomAppleButton: UIButton {
    private lazy var whiteButton = ASAuthorizationAppleIDButton(type: .signIn, style: .white)
    private lazy var blackButton = ASAuthorizationAppleIDButton(type: .signIn, style: .black)
    private var authorizationButton: ASAuthorizationAppleIDButton {
        switch traitCollection.userInterfaceStyle {
        case .dark: return whiteButton
        case .light: return blackButton
        default: return blackButton
        }
    }
    
    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 44)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        authorizationButton.add(for: .touchUpInside) { [weak self] in
            self?.sendActions(for: .touchUpInside)
        }
        setupButton()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        setupButton()
    }
    
    func setupButton() {
        subviews.forEach { $0.removeFromSuperview() }
        addSubview(authorizationButton)
        authorizationButton.addConstraintFill()
    }
}
