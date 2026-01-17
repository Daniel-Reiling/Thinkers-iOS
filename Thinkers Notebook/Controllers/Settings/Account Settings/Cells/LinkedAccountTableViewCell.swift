//
//  LinkedAccountTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class LinkedAccountTableViewCell: UITableViewCell {

    static let reuseIdentifier = "LinkedAccountTableViewCellID"

    // MARK: - Public Properties
    lazy var linkedSwitch: UISwitch = {
        let linkedSwitch = UISwitch()
        linkedSwitch.isOn = false
        linkedSwitch.addTarget(self, action: #selector(onSwitched), for: .valueChanged)
        return linkedSwitch
    }()

    // MARK: - Public Properties
    var onSwitchOff: (() -> Void)?
    var onSwitchOn: (() -> Void)?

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
        accessoryView = linkedSwitch
    }

    // MARK: - Handlers
    @objc func onSwitched() {
        let value = linkedSwitch.isOn
        if value {
            onSwitchOn?()
        } else {
            onSwitchOff?()
        }
    }
}
