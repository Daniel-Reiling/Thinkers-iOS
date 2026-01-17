//
//  FolderDescriptionTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FolderDescriptionTableViewCell: UITableViewCell {

    static let reuseIdentifier = "FolderDescriptionTableViewCellID"

    // MARK: - Public Properties
    var textView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.preferredFont(for: .body, weight: .regular)
        textView.isScrollEnabled = false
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
        contentView.addSubview(textView)
        textView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        textView.addConstraintFromTop(10)
        textView.addConstraintFromBottom(10.0)
    }
}

// MARK: - UITextViewDelegate
extension FolderDescriptionTableViewCell: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        textView.checkPlaceholder()
    }
}
