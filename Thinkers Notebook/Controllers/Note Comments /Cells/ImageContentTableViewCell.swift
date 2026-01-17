//
//  ImageContentTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ImageContentTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    var imageContentView: NoteImageContentView = {
        let imageContentView = NoteImageContentView()
        return imageContentView
    }()

    // MARK: - UIView
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {
        selectionStyle = .none

        contentView.addSubview(imageContentView)
        imageContentView.addConstraintFill()
    }
}
