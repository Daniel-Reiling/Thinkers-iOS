//
//  TextFieldTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class TextFieldTableViewCell: UITableViewCell, Reusable {

    static let reuseIdentifier = "TextFieldTableViewCellID"

    // MARK: - Public Properties
    let textField: PaddedTextField = {
        let textField = PaddedTextField()
        textField.font = UIFont.preferredFont(forTextStyle: .headline)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()

    var textChangedHandler: ((UITextField) -> Void)?

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()

        textField.addTarget(self, action: #selector(onTextChanged), for: .editingChanged)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none

        contentView.addSubview(textField)
        
        textField.addConstraintCenteringY()
        textField.addConstraint(fromLeft: 16, toRight: 16)
    }

    // MARK: - Handlers
    @objc func onTextChanged() {
        textChangedHandler?(textField)
    }
}
