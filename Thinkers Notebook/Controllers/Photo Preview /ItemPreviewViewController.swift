//
//  PhotoPreviewViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher

class ItemPreviewViewController: UIViewController {
    
    // MARK: - Private Properties
    private let imageView = FolderImageView()
    
    init(with item: FolderDisplayable?) {
        super.init(nibName: nil, bundle: nil)
        switch item {
        case let folder as ThinkersFolder:
            setup(with: folder)
        case let note as ThinkersNote:
            setup(with: note)
        default:
            Logger.log(level: .warn, "Unknown item type")
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.addSubview(imageView)
        imageView.addConstraintFill()

        let width: CGFloat = 120.0
        let height: CGFloat = width
        preferredContentSize = CGSize(width: width, height: height)
    }
    
    // MARK: - Private
    private func setup(with note: ThinkersNote) {
        
    }
    
    private func setup(with folder: ThinkersFolder) {
        imageView.configure(withFolder: folder)
    }
}
