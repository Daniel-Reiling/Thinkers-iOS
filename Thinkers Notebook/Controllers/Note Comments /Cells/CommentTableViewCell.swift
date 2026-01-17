//
//  CommentTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class CommentTableViewCell: UITableViewCell, Reusable {

    enum Constants {
        static let authorImageViewSize: CGFloat = 32.0
        static let subCommentAuthorImageViewSize: CGFloat = 22.0
        static let leftSubCommentInset: CGFloat = 20.0
    }

    // MARK: - UI
    var authorImageView: UserImageView = {
        let imageView = UserImageView(image: nil)
        return imageView
    }()

    var replyButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(Asset.commentReply.image, for: .normal)
        button.tintColor = .systemOrange
        return button
    }()

    var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        return label
    }()

    var dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()

    var commentLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.numberOfLines = 0
        return label
    }()

    // MARK: - Public Properties
    var onReply: ((ThinkersComment?) -> Void)?

    // MARK: - Private Properties
    private var comment: ThinkersComment?
    private var leftInsetConstraint: NSLayoutConstraint?
    private var imageViewHeight: NSLayoutConstraint?
    private var imageViewWidth: NSLayoutConstraint?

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

        separatorInset = UIEdgeInsets(top: 0, left: 16 + Constants.authorImageViewSize + 8, bottom: 0, right: 0)

        addSubview(authorImageView)
        leftInsetConstraint = authorImageView.addConstraintFromLeft(16.0)
        authorImageView.addConstraintFromTop(16.0)
        imageViewHeight = authorImageView.addConstraintHeight(Float(Constants.authorImageViewSize))
        imageViewWidth = authorImageView.addConstraintWidth(Float(Constants.authorImageViewSize))

        let innerStackView = UIStackView(arrangedSubviews: [nameLabel, dateLabel])
        innerStackView.axis = .vertical
        innerStackView.spacing = 4.0

        let horizontalStackView = UIStackView(arrangedSubviews: [innerStackView, replyButton])
        horizontalStackView.axis = .horizontal
        horizontalStackView.distribution = .equalSpacing

        let outerStackView = UIStackView(arrangedSubviews: [horizontalStackView, commentLabel])
        outerStackView.axis = .vertical
        outerStackView.spacing = 10.0

        addSubview(outerStackView)
        outerStackView.addConstraintFromTop(16.0, toBottom: 16.0)
        outerStackView.addConstraintFromViewRight(authorImageView, distance: 8.0)
        outerStackView.addConstraintFromRight(16.0)

        replyButton.addTarget(self, action: #selector(didSelectReply(_:)), for: .touchUpInside)
    }

    // MARK: - Handler
    @objc private func didSelectReply(_ sender: UIButton) {
        onReply?(comment)
    }

    // MARK: - Public Methods
    func configure(withComment comment: ThinkersComment, isSubComment: Bool) {
        nameLabel.text = comment.authorName
        dateLabel.text = comment.created.noteDateTimeDisplay
        commentLabel.text = comment.text

        self.comment = comment

        authorImageView.configure(imageURL: comment.authorImageURL, userName: comment.authorName)

        leftInsetConstraint?.constant = isSubComment ? (16.0 + Constants.leftSubCommentInset) : 16.0
        imageViewHeight?.constant = isSubComment ? Constants.subCommentAuthorImageViewSize : Constants.authorImageViewSize
        imageViewWidth?.constant = isSubComment ? Constants.subCommentAuthorImageViewSize : Constants.authorImageViewSize
    }
}
