//
//  PermissionTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class PermissionTableViewCell: UITableViewCell, Reusable {

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .value1, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
