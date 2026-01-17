//
//  BaseSettingsTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class BaseSettingsTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    private lazy var plusButton: UIButton = {
        let button = UIButton()
        button.setInsets(forContentPadding: UIEdgeInsets(top: 2, left: 4, bottom: 2, right: 4), imageTitlePadding: .zero)
        button.titleLabel?.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        button.titleLabel?.text = "THINKERS+"
        button.setTitle("THINKERS+", for: .normal)
        button.setTitleColor(.systemOrange, for: .normal)
        button.tintColor = .systemOrange
        button.layer.borderColor = UIColor.systemOrange.cgColor
        button.layer.borderWidth = 1
        button.layer.cornerRadius = 3
        button.clipsToBounds = true
        button.isUserInteractionEnabled = false
        return button
    }()

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        set(isPlusFeature: false)
    }

    // MARK: - Public Methods
    func set(isPlusFeature isPlus: Bool) {
        contentView.addSubview(plusButton)
        plusButton.addConstraintCenteringY()
        plusButton.addConstraintFromRight(10)
        plusButton.isHidden = !isPlus
    }
}
