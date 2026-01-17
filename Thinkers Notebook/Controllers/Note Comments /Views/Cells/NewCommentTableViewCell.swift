//
//  NewCommentTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NewCommentTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    var profileImageView: UserImageView = {
        let imageView = UserImageView(image: nil)
        return imageView
    }()

    var textView: UITextView = {
        let textView = UITextView()
        textView.text = "Add comment..."
        textView.isScrollEnabled = false
        return textView
    }()

    var sendButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(SFSymbol.paperplaneFill, for: .normal)
        button.tintColor = .systemOrange
        button.isEnabled = false

        return button
    }()

    let containerView: UIView = {
        let container = UIView()
        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 16.0
        container.clipsToBounds = true
        return container
    }()

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none

        addSubview(profileImageView)
        profileImageView.addConstraintFromLeft(16.0)
        profileImageView.addConstraintFromTop(16.0)
        profileImageView.addConstraintHeight(32.0)
        profileImageView.addConstraintWidth(32.0)

        containerView.addSubview(sendButton)
        sendButton.addConstraintHeight(20)
        sendButton.addConstraintWidth(20)
        sendButton.addConstraintFromRight(10.0)
        sendButton.addConstraintCenteringY()

        containerView.addSubview(textView)
        textView.addConstraintFromTop(0.0, toBottom: 0.0)
        textView.addConstraintFromLeft(10.0)
        textView.addConstraintFromViewLeft(sendButton, distance: 10.0)

        addSubview(containerView)
        containerView.addConstraintHeightGreaterOrEuqal(32.0)
        containerView.addConstraintFromViewRight(profileImageView, distance: 10.0)
        containerView.addConstraintFromRight(16.0)
        containerView.addConstraintFromTop(16, toBottom: 16)
    }
}
