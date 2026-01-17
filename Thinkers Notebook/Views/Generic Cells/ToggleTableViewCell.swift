//
//  ToggleTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ToggleTableViewCell: UITableViewCell, Reusable {

    static let reuseIdentifier = "ToggleTableViewCellID"

    // MARK: - Public Properties
    let toggle: UISwitch = {
        let toggle = UISwitch()
        toggle.isOn = false
        return toggle
    }()

    var onToggleHanlder: ((Bool) -> Void)?

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
        toggle.addTarget(self, action: #selector(onToggle), for: .valueChanged)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none
        textLabel?.text = "Toggle"
        accessoryView = toggle
    }

    // MARK: - Handler
    @objc func onToggle() {
        onToggleHanlder?(toggle.isOn)
    }
}
