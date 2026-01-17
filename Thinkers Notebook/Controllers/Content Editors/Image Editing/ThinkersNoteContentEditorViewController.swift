//
//  ThinkersNoteContentEditorViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/12/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ImageEditingViewController: UIViewController {

    // MARK: - Private Properties
    private var note: Note!

    // MARK: - Initializers
    init(note: Note) {
        self.note = note
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavbar()
        setupToolbar()
        setupUI()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = "Edit Document"
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(onDone))
    }

    private func setupToolbar() {
        let spaceToolbarItem = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let addToolBarItem = UIBarButtonItem(image: UIImage(systemName: "plus"), style: .plain, target: nil, action: nil)
        let cropToolBarItem = UIBarButtonItem(image: UIImage(systemName: "crop"), style: .plain, target: nil, action: nil)
        let filterToolbarItem = UIBarButtonItem(image: Asset.filterIcon.image, style: .plain, target: nil, action: nil)
        let rotateToolBarItem = UIBarButtonItem(image: UIImage(systemName: "rotate.left"), style: .plain, target: nil, action: nil)
        let trashToolBarItem = UIBarButtonItem(image: UIImage(systemName: "trash"), style: .plain, target: nil, action: nil)
        setToolbarItems([addToolBarItem, spaceToolbarItem, cropToolBarItem, spaceToolbarItem, filterToolbarItem, spaceToolbarItem, rotateToolBarItem, spaceToolbarItem, trashToolBarItem])
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
    }

    // MARK: - Handlers
    @objc func onDone() {
        dismiss(animated: true, completion: nil)
    }
}
