//
//  FolderItemTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 07/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class FolderItemTableViewCell: UITableViewCell, Reusable {
    let noteImageView = NoteImageView(isSmall: true)
    let topLabel = UILabel()
    let bottomLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    private func setupUI() {
        noteImageView.contentMode = .scaleAspectFill
        noteImageView.layer.cornerRadius = 2
        noteImageView.clipsToBounds = true
        noteImageView.layer.borderColor = UIColor.lightGray.cgColor
        noteImageView.layer.borderWidth = 1
        
        topLabel.numberOfLines = 1
        topLabel.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        topLabel.textColor = .label
        topLabel.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        topLabel.setContentHuggingPriority(.defaultHigh, for: .vertical)
        
        bottomLabel.numberOfLines = 1
        bottomLabel.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        bottomLabel.textColor = .secondaryLabel
        bottomLabel.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        bottomLabel.setContentHuggingPriority(.defaultHigh, for: .vertical)
        
        let textStackView = UIStackView(arrangedSubviews: [topLabel, bottomLabel])
        textStackView.axis = .vertical
        textStackView.spacing = 1.0
        
        contentView.addSubview(noteImageView)
        contentView.addSubview(textStackView)
        
        noteImageView.addConstraintFromLeft(20)
        noteImageView.addConstraintCenteringY()
        noteImageView.addConstraintWidth(29, height: 29)
        
        textStackView.addConstraintFromViewRight(noteImageView, distance: 10)
        textStackView.addConstraintCenteringY(noteImageView, offset: 0)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
