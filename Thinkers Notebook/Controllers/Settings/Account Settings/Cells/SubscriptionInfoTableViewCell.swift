//
//  SubscriptionInfoTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Purchases

class SubscriptionInfoTableViewCell: UITableViewCell {

    static let reuseIdentifier = "SubscriptionInfoTableViewCellID"

    enum Constants {
        static let imageSize: CGFloat = 40.0
    }

    // MARK: - Public Properties
    let badgeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = Asset.premium.image
        return imageView
    }()

    let accountTypeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .headline, weight: .regular)
        return label
    }()

    let accountRenewalLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .subheadline, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()

    lazy var actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Upgrade", for: .normal)
        button.setTitleColor(.systemOrange, for: .normal)
        button.addTarget(self, action: #selector(onAction), for: .touchUpInside)
        return button
    }()

    private let loadingIndicator = UIActivityIndicatorView()

    // MARK: - Public Properties
    var onSubscribe: (() -> Void)?
    var onCancelSubscription: (() -> Void)?

    // MARK: - Private Properties
    private var isSubscribed = false

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        setupUI()
        loadSubscriptionStatus()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        loadSubscriptionStatus()
    }

    // MARK: - Private Methods
    private func setupUI() {

        selectionStyle = .none

        contentView.addSubview(loadingIndicator)
        loadingIndicator.addConstraintCenteringXY()
        loadingIndicator.startAnimating()

        contentView.addSubview(badgeImageView)
        badgeImageView.addConstraintCenteringY()
        badgeImageView.addConstraint(CGSize(width: Constants.imageSize, height: Constants.imageSize))
        badgeImageView.addConstraintFromLeft(20.0)

        let textStackView = UIStackView(arrangedSubviews: [accountTypeLabel, accountRenewalLabel])
        textStackView.axis = .vertical

        contentView.addSubview(actionButton)
        actionButton.addConstraintFromRight(16)
        actionButton.addConstraintCenteringY()

        contentView.addSubview(textStackView)
        textStackView.addConstraintFromViewRight(badgeImageView, distance: 10.0)
        textStackView.addConstraintCenteringY()
    }

    func loadSubscriptionStatus() {
        SubscriptionManager.purchaserInfo { [weak self] (info, isSub) in

            if let renewalDate = info?.entitlements.all[SubscriptionManager.Constants.plusSubscriptionEntitlementKey]?.expirationDate {
                self?.configure(isSubscribed: isSub, renewalDate: renewalDate.nextSubscriptionRenewalFormat)
                return
            }

            self?.configure(isSubscribed: isSub, renewalDate: nil)
        }
    }

    private func configure(isSubscribed: Bool, renewalDate: String?) {

        self.isSubscribed = isSubscribed

        loadingIndicator.stopAnimating()
        loadingIndicator.removeFromSuperview()

        if isSubscribed {

            accountTypeLabel.text = "THINKERS Plus Account"

            actionButton.titleLabel?.text = "Cancel"
            actionButton.setTitle("Cancel", for: .normal)
            actionButton.setTitleColor(.secondaryLabel, for: .normal)

            badgeImageView.image = Asset.premium.image

            if renewalDate != nil {
                accountRenewalLabel.isHidden = false
                accountRenewalLabel.text = "Next Renewal: \(renewalDate!)"
            }
        } else {
            accountTypeLabel.text = "Free Account"
            actionButton.titleLabel?.text = "Upgrade"
            actionButton.setTitle("Upgrade", for: .normal)
            actionButton.setTitleColor(.systemOrange, for: .normal)
            badgeImageView.image = Asset.nonPremium.image

            accountRenewalLabel.isHidden = true
        }
    }

    // MARK: - Handlers
    @objc func onAction() {

        if isSubscribed {
            onCancelSubscription?()
        } else {
            onSubscribe?()
        }
    }
}
