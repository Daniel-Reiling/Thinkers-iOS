//
//  FolderContextPreviewViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/15/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import SwiftUI

class FolderContextPreviewViewController: UIViewController {

    // MARK: - UI
    private let folderImageView = FolderImageView()

    // MARK: - Initializers
    init(_ folder: ThinkersFolder) {
        super.init(nibName: nil, bundle: nil)
        folderImageView.configure(withFolder: folder, downsizing: false)
        preferredContentSize = CGSize(width: 200, height: 180)
    }

    required init?(coder: NSCoder) {
        fatalError("No storyboards here..")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        view.addSubview(folderImageView)
        folderImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            folderImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            folderImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            folderImageView.topAnchor.constraint(equalTo: view.topAnchor, constant: 10),
            folderImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -10)
        ])
    }
}
