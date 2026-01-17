//
//  FolderGridCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Kingfisher
import UIKit
import SwiftUI

class FolderGridCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - Private Properties
    let folderImage = UIView()
    
    let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .semibold)
        label.numberOfLines = 1
        label.text = "folder name"
        label.textColor = .label
        label.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        label.setContentHuggingPriority(.defaultHigh, for: .vertical)
        return label
    }()

    let itemCountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        label.numberOfLines = 1
        label.text = "count"
        label.textColor = .secondaryLabel
        label.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        label.setContentHuggingPriority(.defaultHigh, for: .vertical)
        return label
    }()

    private var shouldSetImage: Bool = false
    private let folderImageViewModel = FolderImageViewModel()
    private var folderImageViewController: UIHostingController<FolderItemView>

    // MARK: - UICollectionViewCell
    override init(frame: CGRect) {
        folderImageViewController = UIHostingController(rootView: FolderItemView(folderImageViewModel: folderImageViewModel))
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    // MARK: - Public Methods
    func configure(withFolder folder: ThinkersFolder) {
        reset()
        nameLabel.text = folder.name
        itemCountLabel.text = "\(folder.itemCount ?? 0)"
        folderImageViewModel.folder = folder
    }

    func configureAsMainFolder(_ itemCount: Int) {
        reset()
        nameLabel.text = GlobalConstants.MainFolderInformation.name
        itemCountLabel.text = "\(itemCount)"
        folderImageViewModel.folder = nil
    }

    // MARK: - Private Methods
    private func setupUI() {

        folderImage.backgroundColor = .red

        folderImage.addSubview(folderImageViewController.view)
        folderImageViewController.view.addConstraintFill()

        let textStackView = UIStackView(arrangedSubviews: [nameLabel, itemCountLabel])
        textStackView.axis = .vertical
        textStackView.spacing = 1.0

        let stackview = UIStackView(arrangedSubviews: [folderImage, textStackView])
        stackview.axis = .vertical
        stackview.spacing = 4.0

        addSubview(stackview)
        stackview.addConstraintFill()
    }

    func reset() {
        nameLabel.text = nil
        itemCountLabel.text = nil
    }
}
