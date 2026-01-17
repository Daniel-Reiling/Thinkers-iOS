//
//  TagEditTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class TagEditTableViewController: UITableViewController {

    // MARK: - Private Properties
    private let actionBarButtonItem: UIBarButtonItem = {
        let barButtonItem = UIBarButtonItem(title: "", style: .done, target: self, action: #selector(onDone))
        barButtonItem.isEnabled = false
        return barButtonItem
    }()

    private let previousTagName: String?

    // MARK: - Intitializers
    init(previousTagName: String? = nil) {
        self.previousTagName = previousTagName
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UITableViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupTableView()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = (previousTagName == nil) ? "New Tag": "Edit Tag"
        actionBarButtonItem.title = (previousTagName == nil) ? "Create" : "Update"

        let cancelBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(onCancel))
        navigationItem.leftBarButtonItem = cancelBarButtonItem
    }

    private func setupTableView() {
        tableView.allowsSelection = false
        tableView.tableFooterView = UIView()
    }

    // MARK: - Handlers
    @objc func onCancel() {
        self.dismiss(animated: true, completion: nil)
    }

    @objc func onDone() {

    }

    @objc func onCreate() {
        // Collect information
        guard let name = nameTextField.text, name.count > 0 else { return }

        // Create Folder
        Server.shared.addNewUserTag(name)

        // Return
        self.dismiss(animated: true, completion: nil)
    }
}
