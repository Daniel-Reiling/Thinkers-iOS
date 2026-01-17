//
//  NoteEditTagSelectionTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import SwiftUI

protocol NoteEditTagSelectionViewControllerDelegate: AnyObject {
    func tagSelectionViewController(_ controller: NoteEditTagSelectionTableViewController, didUpdateSelectedTags tags: [String])
}

class NoteEditTagSelectionTableViewController: BaseTableViewController {

    // MARK: - Public Properties
    weak var delegate: NoteEditTagSelectionViewControllerDelegate?

    // MARK: - Private Properties
    private var usersTags: [String] = []
    private var selectedTags: [String] = []

    private var observerRegistrations: [ObserverRegistration] = []

    // MARK: - Initializers
    init(currentTags: [String]? = nil) {
        self.selectedTags = currentTags ?? []
        super.init(style: .plain)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UITableViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupTableView()
        loadUserTags()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = Strings.NoteEdit.tags

        let addBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(onAdd))
        navigationItem.rightBarButtonItem = addBarButtonItem
    }

    private func setupTableView() {
        tableView.register(NoteEditTagSelectionTableViewCell.self, forCellReuseIdentifier: NoteEditTagSelectionTableViewCell.reuseIdentifier)
    }

    private func loadUserTags() {
        cancellables.append(
            Server.mainViewModel.$user.sink(receiveValue: { [weak self] user in
                DispatchQueue.main.async { [weak self] in
                    self?.usersTags = user?.tags ?? []
                    self?.tableView.reloadData()
                }
            })
        )
    }

    // MARK: - Handlers
    @objc func onAdd() {

        var addTagView = AddTagContentView(tag: "", previousTag: nil)

        addTagView.onSelected = { [weak self] newtag in
            guard let self = self else { return }
            self.selectedTags.append(newtag)
            self.tableView.reloadData()
            self.delegate?.tagSelectionViewController(self, didUpdateSelectedTags: self.selectedTags)
        }

        show(UIHostingController(rootView: addTagView), sender: nil)
    }
}

// MARK: - UITableViewDataSource
extension NoteEditTagSelectionTableViewController {

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return usersTags.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: NoteEditTagSelectionTableViewCell.reuseIdentifier) as? NoteEditTagSelectionTableViewCell else { return UITableViewCell() }

        let tag = usersTags[indexPath.row]

        cell.tagTitleLabel.text = tag

        if selectedTags.contains(tag) {
            cell.isChosen = true
        }

        return cell
    }
}

// MARK: - UITableViewDelegate
extension NoteEditTagSelectionTableViewController {
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let cell = tableView.cellForRow(at: indexPath) as? NoteEditTagSelectionTableViewCell else { return }
        let tag = usersTags[indexPath.row]
        if selectedTags.contains(tag) {
            selectedTags = selectedTags.filter({ $0 != tag })
            cell.isChosen = false
        } else {
            selectedTags.append(tag)
            cell.isChosen = true
        }

        delegate?.tagSelectionViewController(self, didUpdateSelectedTags: selectedTags)
    }
}
