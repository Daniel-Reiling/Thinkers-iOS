//
//  NoteEditFolderSelectionTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/21/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher

class NoteEditFolderSelectionTableViewCell: UITableViewCell, Reusable {

       // MARK: - UI
    var folderImageView: CompactFolderImageView = {
        let imageView = CompactFolderImageView()
        return imageView
    }()

    var titleLabel: UILabel = {
        let label = UILabel()
        return label
    }()

    // MARK: - Public Properties
    var folder: ThinkersFolder?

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
        accessoryType = .disclosureIndicator

        addSubview(folderImageView)
        leftLayoutContraint = folderImageView.addConstraintFromLeft(16.0)
        folderImageView.addConstraintCenteringY()
        folderImageView.addConstraintHeight(30.0)
        folderImageView.addConstraintWidth(30.0)

        addSubview(titleLabel)
        titleLabel.addConstraintFromViewRight(folderImageView, distance: 10.0)
        titleLabel.addConstraintFromTop(0.0, toBottom: 0.0)
        titleLabel.addConstraintFromRight(30.0)
    }

    // MARK: - Public Methods
    func configure(withFolderID folderID: String?) {

        guard let folderID = folderID else {
            displayNoFolderInfo()
            return
        }

        _ = Server.mainViewModel.$folders.sink { [weak self] folders in
            if let folder = folders.first(where: { $0.documentID == folderID }) {
                self?.configure(withFolder: folder)
            }
        }
    }

    func configure(withFolder folder: ThinkersFolder) {
        self.folder = folder
        titleLabel.text = folder.name
        folderImageView.configure(withFolder: folder)
    }

    private func displayNoFolderInfo() {
        folderImageView.configureAsMainTinyFolderImage()
        titleLabel.text = GlobalConstants.MainFolderInformation.name
    }
}
