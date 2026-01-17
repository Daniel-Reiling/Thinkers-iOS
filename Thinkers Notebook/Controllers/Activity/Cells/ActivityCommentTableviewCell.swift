//
//  NotificationTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ActivityCommentTableviewCell: UITableViewCell, Reusable {

    // MARK: - UI
    var noteImageView: NoteImageView = {
        let imageView = NoteImageView()
        imageView.backgroundColor = .secondarySystemBackground
        imageView.layer.cornerRadius = 5.0
        imageView.clipsToBounds = true
        return imageView
    }()

    var userImageView: UserImageView = {
        let imageView = UserImageView(image: nil)
        return imageView
    }()

    var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.numberOfLines = 1
        return label
    }()

    var dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        return label
    }()

    var commentLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        label.numberOfLines = 2
        return label
    }()

    var overlay: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.clear
        view.isUserInteractionEnabled = false
        view.isHidden = true
        return view
    }()

    var background: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.1)
        view.isHidden = true
        return view
    }()

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        accessoryType = .disclosureIndicator
        separatorInset = UIEdgeInsets(top: 0.0, left: 117.0, bottom: 0.0, right: 0.0)

        addSubview(noteImageView)
        noteImageView.addConstraintHeight(85)
        noteImageView.addConstraintWidth(85)
        noteImageView.addConstraintFromLeft(20)
        noteImageView.addConstraintCenteringY()

        userImageView.addConstraintHeight(20.0)
        userImageView.addConstraintWidth(20.0)

        let horizontalStackView = UIStackView(arrangedSubviews: [userImageView, nameLabel])
        horizontalStackView.axis = .horizontal
        horizontalStackView.spacing = 6.0

        let topStackView = UIStackView(arrangedSubviews: [horizontalStackView, dateLabel])
        topStackView.axis = .vertical
        topStackView.spacing = 6.0

        let stackView = UIStackView(arrangedSubviews: [topStackView, commentLabel])
        stackView.axis = .vertical
        stackView.spacing = 10.0

        addSubview(stackView)
        stackView.addConstraintFromViewRight(noteImageView, distance: 16.0)
        stackView.addConstraintFromRight(30.0)
        stackView.addConstraintFromTop(16.0)
        stackView.addConstraintHeightLessOrEuqal(85.0)

        addSubview(overlay)
        overlay.addConstraintFill()

        insertSubview(background, at: 0)
        background.addConstraintFill()
    }

    // MARK: - Public Methods
    func configure(withComment comment: ThinkersComment, isRead: Bool) {
        nameLabel.text = comment.authorName
        dateLabel.text = comment.created.noteDateTimeDisplay
        commentLabel.text = comment.text
        userImageView.configure(imageURL: comment.authorImageURL, userName: comment.authorName)

        overlay.isHidden = !isRead
        background.isHidden = isRead
    }
}
