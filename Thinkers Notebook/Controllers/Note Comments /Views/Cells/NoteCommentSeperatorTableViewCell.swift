//
//  NoteCommentSeperatorTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteCommentSeperatorTableViewCell: UITableViewCell, Reusable {

    enum Constants {
        static let seperatorHeight: Float = 0.5
    }

    // MARK: - UI
    var seperatorView: UIView = {
        let view = UIView()
        view.backgroundColor = Asset.noteContentBorder.color
        view.clipsToBounds = true
        return view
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

        addSubview(seperatorView)
        seperatorView.addConstraint(fromLeft: 0.0, toRight: 0.0)
        seperatorView.addConstraintFromTop(0.0, toBottom: 0.0)
        seperatorView.addConstraintHeight(Constants.seperatorHeight)
    }
}
