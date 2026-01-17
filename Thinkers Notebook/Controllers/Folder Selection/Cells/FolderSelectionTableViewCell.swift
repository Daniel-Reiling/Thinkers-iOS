//
//  FolderSelectionTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/20/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher

class FolderSelectionTableViewCell: UITableViewCell, Reusable {

    // MARK: - UI
    var folderImageView: CompactFolderImageView = {
        let imageView = CompactFolderImageView()
        return imageView
    }()

    var titleLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    var expandedArrow: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .secondaryLabel
        return imageView
    }()

    // MARK: - Private Properties
    private var leftLayoutContraint: NSLayoutConstraint?
    private var shouldSetImage: Bool = false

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

        indentationWidth = 20.0

        addSubview(folderImageView)
        leftLayoutContraint = folderImageView.addConstraintFromLeft(16.0)
        folderImageView.addConstraintCenteringY()
        folderImageView.addConstraintHeight(30.0)
        folderImageView.addConstraintWidth(30.0)

        addSubview(expandedArrow)
        expandedArrow.addConstraintFromRight(16.0)
        expandedArrow.addConstraintCenteringY()
        expandedArrow.addConstraintHeight(20.0)
        expandedArrow.addConstraintWidth(20.0)

        addSubview(titleLabel)
        titleLabel.addConstraintFromViewRight(folderImageView, distance: 10.0)
        titleLabel.addConstraintFromTop(0.0, toBottom: 0.0)
        titleLabel.addConstraintFromViewLeft(expandedArrow, distance: 10.0)
    }

    // MARK: - Public Methods
    func configure(withFolder folder: ThinkersFolder) {
        titleLabel.text = folder.name
        folderImageView.configure(withFolder: folder)
    }

    func configure(withExpandableFolder expandableFolder: FolderSelectionTableViewController.ExpandableFolder) {
        titleLabel.text = expandableFolder.folder.name
        leftLayoutContraint?.constant = 16.0 * CGFloat(expandableFolder.depth + 1)
        folderImageView.configure(withFolder: expandableFolder.folder)
        if expandableFolder.subfolders.count <= 0 {
            expandedArrow.image = nil
        } else {
            setExpanded(expandableFolder.isExpanded)
        }
    }

    func setExpanded(_ isExpanded: Bool) {
        expandedArrow.image = isExpanded ? UIImage(systemName: "chevron.down") : UIImage(systemName: "chevron.right")
    }
}
