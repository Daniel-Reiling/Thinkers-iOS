//
//  CommentTextField.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class CommentTextField: UIView {

    // MARK: - UI
    let userImageView: UserImageView = {
        let imageView = UserImageView(image: nil)
        imageView.backgroundColor = .blue
        return imageView
    }()

    let textField: UITextField = {
        let textField = UITextField()
        textField.backgroundColor = .secondarySystemBackground
        return textField
    }()

    let sendButton: UIButton = {
        let button = UIButton()
        button.backgroundColor = .secondaryLabel
        button.setImage(UIImage(systemSymbol: .paperplaneFill), for: .normal)
        return button
    }()

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(userImageView)
        userImageView.addConstraintHeight(40)
        userImageView.addConstraintWidth(40)
        userImageView.addConstraintFromTop(8)
        userImageView.addConstraintFromLeft(16)

        addSubview(sendButton)
        sendButton.addConstraintHeight(40)
        sendButton.addConstraintWidth(40)
        sendButton.addConstraintFromBottom(8)
        sendButton.addConstraintFromRight(16)

        addSubview(textField)

        textField.addConstraintFromViewRight(userImageView, distance: 8)
        textField.addConstraintFromViewLeft(sendButton, distance: 8)
        textField.addConstraintFromTop(8, toBottom: 8)
    }
}
