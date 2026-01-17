//
//  CommentInputBar.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import MessageInputBar

class CommentInputBar: MessageInputBar {

    // MARK: - UI
    var userImageView: UserImageView = {
        let imageView = UserImageView(image: nil)
        return imageView
    }()

    var infoLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    private var cancelButton: InputItem!

    // MARK: - Public Properties
    var onCancel: (() -> Void)?

    // MARK: - MessageInputBar
    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
        createCancelButton()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func configure() {

        inputTextView.backgroundColor = .systemBackground
        inputTextView.placeholderTextColor = .secondaryLabel

        inputTextView.textContainerInset = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 36)
        inputTextView.placeholderLabelInsets = UIEdgeInsets(top: 8, left: 20, bottom: 8, right: 36)

        inputTextView.layer.cornerRadius = 16.0
        inputTextView.layer.masksToBounds = true
        inputTextView.backgroundColor = .secondarySystemBackground
        inputTextView.scrollIndicatorInsets = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)

        setRightStackViewWidthConstant(to: 38, animated: false)

        sendButton.tintColor = .systemOrange
        sendButton.image = UIImage(systemSymbol: .paperplaneFill)
        sendButton.title = nil
        sendButton.layer.cornerRadius = 16

        setStackViewItems([sendButton, InputBarButtonItem.fixedSpace(2)], forStack: .right, animated: false)
        sendButton.contentEdgeInsets = UIEdgeInsets(top: 2, left: 2, bottom: 2, right: 2)
        sendButton.setSize(CGSize(width: 36, height: 36), animated: false)

        textViewPadding.right = -38
        separatorLine.isHidden = true
        backgroundView.backgroundColor = .systemBackground
        isTranslucent = false
    }

    private func createCancelButton() {
        let cancel = InputBarButtonItem()
        cancel.configure({
            $0.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
            $0.tintColor = .secondaryLabel
            $0.setSize(CGSize(width: 36, height: 36), animated: false)
        }).onTouchUpInside({ [weak self] _ in
            self?.onCancelButton()
        })

        cancelButton = cancel
    }

    private func addcancelButton() {
        setLeftStackViewWidthConstant(to: 38, animated: true)
        setStackViewItems([cancelButton], forStack: .left, animated: true)
    }

    private func removeCancelButton() {
        setLeftStackViewWidthConstant(to: 0, animated: true)
        setStackViewItems([cancelButton], forStack: .left, animated: true)
    }

    private func onCancelButton() {
        reset()
        onCancel?()
    }

    // MARK: - Public Methods
    func startReplyingTo(comment: ThinkersComment) {
        addcancelButton()
        inputTextView.placeholder = "Reply to \(comment.authorName ?? "comment")..."
        inputTextView.becomeFirstResponder()
    }

    func startAnnotationComment(_ point: CGPoint) {
        addcancelButton()
        inputTextView.placeholder = String(format: "Comment at point (%.2f, %.2f)...", point.x, point.y)
        inputTextView.becomeFirstResponder()
    }

    func reset() {
        removeCancelButton()
        inputTextView.placeholder = "Add comment..."
        inputTextView.text = ""
        inputTextView.resignFirstResponder()
    }

}
