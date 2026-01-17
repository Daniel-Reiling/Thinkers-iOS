//
//  TextViewTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class TextViewTableViewCell: UITableViewCell, Reusable {

    static let reuseIdentifier = "TextViewTableViewCellID"

    // MARK: - Public Properties
    var infoLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .caption1)
        label.textColor = .secondaryLabel
        label.text = "Info Label"
        return label
    }()

    var textView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.systemFont(ofSize: 16.0, weight: .regular)
        return textView
    }()

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        textView.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none

        contentView.addSubview(infoLabel)
        infoLabel.addConstraintHeight(12.0)
        infoLabel.addConstraint(fromLeft: 16.0, toRight: 16.0)
        infoLabel.addConstraintFromTop(10.0)

        contentView.addSubview(textView)
        textView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        textView.addConstraintFromViewBottom(infoLabel, distance: 10.0)
        textView.addConstraintFromBottom(10.0)
    }
}

// MARK: - UITextViewDelegate
extension TextViewTableViewCell: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        textView.checkPlaceholder()
    }
}
