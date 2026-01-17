//
//  FolderPublicToggleTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FolderPublicToggleTableViewCell: UITableViewCell {

    static let reuseIdentifier = "FolderPublicToggleTableViewCellID"

    // MARK: - Public Properties
    let publicToggle: UISwitch = {
        let toggle = UISwitch()
        toggle.isOn = false
        return toggle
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
        textLabel?.text = Strings.FolderEdit.publicFolder
        accessoryView = publicToggle
    }
}
