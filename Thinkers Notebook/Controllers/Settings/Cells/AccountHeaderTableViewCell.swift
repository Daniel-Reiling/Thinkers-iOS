//
//  AccountHeaderTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import UIKit

class AccountHeaderTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    private var userImageView: UserImageView = {
        let imageView = UserImageView(image: nil)
        return imageView
    }()

    private var nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .headline, weight: .regular)
        return label
    }()

    private var accountTypeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .subheadline, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()

    // MARK: - Private Properties
    private var cancellables: [AnyCancellable] = []

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)

        setupUI()
        loadUserInfo()
        loadSubscriptionStatus()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIScreen.main.bounds.width, height: 50)
    }

    // MARK: - Private Methods
    private func setupUI() {

        contentView.addSubview(userImageView)
        userImageView.addConstraintHeight(40)
        userImageView.addConstraintWidth(40)
        userImageView.addConstraintCenteringY()
        userImageView.addConstraintFromLeft(16)

        let stackView = UIStackView(arrangedSubviews: [nameLabel, accountTypeLabel])
        stackView.axis = .vertical
        stackView.spacing = 2

        contentView.addSubview(stackView)
        stackView.addConstraintFromViewRight(userImageView, distance: 10)
        stackView.addConstraintCenteringY()
        stackView.addConstraintFromRight(40)

        accessoryType = .disclosureIndicator
    }

    private func loadUserInfo() {
        cancellables.append(
            Server.mainViewModel.$user.sink(receiveValue: { [weak self] user in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    if let user = user {
                        self.nameLabel.text = user.name
                        self.userImageView.configure(imageURL: user.imageURL, userName: user.name)
                    }
                }
            })
        )
    }

    private func loadSubscriptionStatus() {
        SubscriptionManager.isSubscribed { [weak self] (isSub) in
            self?.accountTypeLabel.text = isSub ? "THINKERS Plus Account" : "Free Account"
        }
    }
}
