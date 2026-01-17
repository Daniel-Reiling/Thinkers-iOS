//
//  NoteEditTagSelectionTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteEditTagSelectionTableViewCell: UITableViewCell {

    static let reuseIdentifier = "NoteEditTagSelectionTableViewCellID"

    // MARK: - IBOutlets
    let tagTitleLabel = PaddedLabel()

    // MARK: - Public Properties
    var isChosen: Bool = false {
        didSet {
            accessoryType = (isChosen) ? .checkmark : .none
        }
    }

    // MARK: - UITableViewCell
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        print("init coder")
    }

    // MARK: - Private Methods
    private func setupUI() {

        tintColor = UIColor(named: Asset.thinkersPrimary.name)

        tagTitleLabel.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.2)
        tagTitleLabel.textColor = UIColor(named: Asset.tagTextColor.name)
        tagTitleLabel.font = UIFont.systemFont(ofSize: 15.0, weight: .medium)
        tagTitleLabel.setInsets(edgeInsets: UIEdgeInsets(top: 4.0, left: 8.0, bottom: 4.0, right: 8.0))
        tagTitleLabel.layer.cornerRadius = 4.0
        tagTitleLabel.clipsToBounds = true
        tagTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(tagTitleLabel)
        NSLayoutConstraint.activate([
            tagTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20.0),
            tagTitleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
}
