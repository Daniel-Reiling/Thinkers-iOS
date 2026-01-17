//
//  ManageTagsTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseFirestore
import SwiftUI
import UIKit

class ManageTagsTableViewController: UITableViewController {
    enum Constants {
        static let tagCellID = "TagTableViewCellID"
    }

    // MARK: - Private Properties
    private var tags: [String] = []
    private var listener: ListenerRegistration?

    // MARK: - Initializers
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Not Implemented")
    }

    // MARK: - UITableViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupTableView()
        loadUserTags()
    }

    deinit {
        listener?.remove()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = Strings.ManageTags.manageTags

        let addTagBarButtonItem = UIBarButtonItem(title: Strings.ManageTags.addTag, style: .done, target: self, action: #selector(onAdd))
        navigationItem.rightBarButtonItem = addTagBarButtonItem
    }

    private func setupTableView() {
        tableView.allowsSelection = false
        tableView.register(TagTableViewCell.self, forCellReuseIdentifier: TagTableViewCell.reuseIdentifier)
    }

    private func loadUserTags() {
        let database = Firestore.firestore()
        listener = database.collection("Users").document(UserManager.userID).addSnapshotListener({ [weak self] snapshot, _ in
            guard let self = self else { return }
            guard let snapshot = snapshot, let dict = snapshot.data() else { return }
            guard let user = ThinkersUser.decode(fromDict: dict, documentID: snapshot.documentID) else { return }
            self.tags = user.tags
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        })
    }

    private func confirmTagDeletion(at indexPath: IndexPath) {

        let tag = tags[indexPath.row]
        let alertController = UIAlertController(title: Strings.ManageTags.delete,
                                                    message: Strings.ManageTags.deleteTagConfirmationMessage(tag),
                                                    preferredStyle: .actionSheet)
        alertController.addAction(UIAlertAction(title: Strings.ManageTags.delete, style: .destructive, handler: { (_) in
            Server.update.removeTag(tag)
        }))
        alertController.addAction(UIAlertAction(title: Strings.ManageTags.cancel, style: .cancel, handler: nil))
        present(alertController, animated: true, completion: nil)
    }

    private func editTag(_ tag: String) {
        var addTagView = AddTagContentView(tag: tag, previousTag: tag)
        addTagView.onDismiss = { [weak self] in self?.dismiss(animated: true, completion: nil) }
        present(UIHostingController(rootView: addTagView).withBaseNavigationController, animated: true, completion: nil)
    }

    // MARK: - Handlers
    @objc func onAdd() {
        var addTagView = AddTagContentView(tag: "", previousTag: nil)
        addTagView.onDismiss = { [weak self] in self?.dismiss(animated: true, completion: nil) }
        self.present(UIHostingController(rootView: addTagView).withBaseNavigationController, animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource
extension ManageTagsTableViewController {
    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tags.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TagTableViewCell.reuseIdentifier) as? TagTableViewCell else { return UITableViewCell() }
        cell.tagTitleLabel.text = tags[indexPath.row]
        return cell
    }

    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let editAction = UIContextualAction(style: .normal, title: Strings.ManageTags.edit) { [weak self] _, _, completion in
            guard let self = self else { return }
            let previousTagName = self.tags[indexPath.row]
            self.editTag(previousTagName)
            completion(true)
        }
        editAction.backgroundColor = UIColor.systemGray

        let deleteAction = UIContextualAction(style: .destructive, title: Strings.ManageTags.delete) { [weak self] _, _, completion in
            self?.confirmTagDeletion(at: indexPath)
            completion(true)
        }
        deleteAction.backgroundColor = UIColor.systemRed

        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }
}
