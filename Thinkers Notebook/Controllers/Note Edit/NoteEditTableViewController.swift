//
//  NoteEditTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteEditTableViewController: UITableViewController {

    enum Constants {
        static let nameEditTableViewCellID = "NameEditTableViewCellID"
        static let sharedToggleTableViewCellID = "SharedToggleTableViewCellID"
        static let noteDescriptionTableViewCellID = "NoteDescriptionTableViewCellID"
    }

    // MARK: - Types
    enum Section {
        case main
    }

    enum CellType: Hashable {
        case name(currentName: String?)
        case sharedToggle(isShared: Bool?)
        case tags(currentTags: [String]?)
        case description(currentDescription: String?)
        case folder(folderID: String?)
    }

    // MARK: - UI
    lazy var actionButton: UIBarButtonItem = {
        let actionButton = UIBarButtonItem(title: Strings.NoteEdit.update, style: .done, target: self, action: #selector(onDone))
        return actionButton
    }()

    // MARK: - Private Properties
    private var noteToEdit: ThinkersNote?
    private var dataSource: UITableViewDiffableDataSource<Section, CellType>!

    // MARK: - Initializers
    init(noteToEdit: ThinkersNote? = nil) {
        self.noteToEdit = noteToEdit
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
        configureDataSource()
        updateUI(animated: false)
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = Strings.NoteEdit.editNote

        let backItem = UIBarButtonItem()
        backItem.title = Strings.NoteEdit.back
        navigationItem.backBarButtonItem = backItem

        let cancelBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(onCancel))
        navigationItem.leftBarButtonItem = cancelBarButtonItem
        navigationItem.rightBarButtonItem = actionButton
    }

    private func setupTableView() {
        tableView.tableFooterView = UIView()
        tableView.register(cellType: TextFieldTableViewCell.self)
        tableView.register(cellType: ToggleTableViewCell.self)
        tableView.register(cellType: TextViewTableViewCell.self)
        tableView.register(cellType: NoteTagEditTableViewCell.self)
        tableView.register(cellType: NoteEditFolderSelectionTableViewCell.self)
    }

    private func validateInputs() {
        actionButton.isEnabled = true
    }

    // MARK: - Handlers
    @objc func onDone() {

        // COLLECT NAME
        guard let nameIndexPath = dataSource.indexPath(for: .name(currentName: noteToEdit?.name)) else { return }
        guard let name = (tableView.cellForRow(at: nameIndexPath) as? TextFieldTableViewCell)?.textField.text else { return }
        guard name != "" else { return }

        // COLLECT IS SHARED
        guard let isSharedIndexPath = dataSource.indexPath(for: .sharedToggle(isShared: noteToEdit?.isShared)) else { return }
        guard let isShared = (tableView.cellForRow(at: isSharedIndexPath) as? ToggleTableViewCell)?.toggle.isOn else { return }

        // COLLECT TAGS
        guard let tagsIndexPath = dataSource.indexPath(for: .tags(currentTags: noteToEdit?.tags)) else { return }
        guard let tags = (tableView.cellForRow(at: tagsIndexPath) as? NoteTagEditTableViewCell)?.tags else { return }

        // COLLECT Description
        guard let descriptionIndexPath = dataSource.indexPath(for: .description(currentDescription: noteToEdit?.description)) else { return }
        let description = (tableView.cellForRow(at: descriptionIndexPath) as? TextViewTableViewCell)?.textView.text

        // COLLECT FOLDER
        guard let folderIndexPath = dataSource.indexPath(for: .folder(folderID: noteToEdit?.folderID)) else { return }
        guard let folderCell = tableView.cellForRow(at: folderIndexPath) as? NoteEditFolderSelectionTableViewCell else { return }
        let newFolder = folderCell.folder

        // Update note with description
        if var note = noteToEdit {
            note.name = name
            note.isShared = isShared
            note.tags = tags
            note.description = description

            if let updatedFolder = newFolder {
                note.folderID = updatedFolder.documentID
            }

            // UPDATE OR CREATE
            Server.update.updateNote(note)
        }

        dismiss(animated: true, completion: nil)
    }

    @objc func onCancel() {
        dismiss(animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource
extension NoteEditTableViewController {

    private func configureDataSource() {
        
        dataSource = UITableViewDiffableDataSource<Section, CellType>(tableView: tableView, cellProvider: { (tableView, indexPath, type) -> UITableViewCell? in
            switch type {
            case .name(let currentName):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: TextFieldTableViewCell.self)
                cell.textField.placeholder = Strings.NoteEdit.namePlaceholder
                cell.textField.text = currentName
                cell.textField.clearButtonMode = .whileEditing
                cell.textChangedHandler = { [weak self] _ in self?.validateInputs() }
                return cell
            case .sharedToggle(let isShared):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ToggleTableViewCell.self)
                cell.textLabel?.text = Strings.NoteEdit.publicNote
                cell.toggle.isOn = isShared ?? false
                cell.onToggleHanlder = { [weak self] _ in self?.validateInputs() }
                return cell
            case .folder(let folderID):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: NoteEditFolderSelectionTableViewCell.self)
                cell.configure(withFolderID: folderID)
                return cell
            case.tags(let currentTags):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: NoteTagEditTableViewCell.self)
                cell.configure(withTags: currentTags)
                return cell
            case .description(let currentDescription):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: TextViewTableViewCell.self)
                cell.infoLabel.text = Strings.NoteEdit.noteDescriptionInfoTitle
                cell.textView.setPlaceholder(Strings.NoteEdit.descriptionPlaceholder)
                cell.textView.text = currentDescription
                cell.textView.checkPlaceholder()
                cell.separatorInset = UIEdgeInsets(top: 0.0, left: tableView.frame.width, bottom: 0.0, right: 0.0)
                return cell
            }
        })
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = dataSource.itemIdentifier(for: indexPath)
        switch type {
        case .description: return 200.0
        case .folder: return 44.0
        default: return UITableView.automaticDimension
        }
    }

    private func updateUI(animated: Bool = true) {

        var snapshot = NSDiffableDataSourceSnapshot<Section, CellType>()
        snapshot.appendSections([.main])

        let note = noteToEdit

        snapshot.appendItems([
            .name(currentName: note?.name),
            .sharedToggle(isShared: note?.isShared),
            .folder(folderID: noteToEdit?.folderID),
            .tags(currentTags: note?.tags),
            .description(currentDescription: note?.description)
        ])

        dataSource.apply(snapshot, animatingDifferences: animated, completion: nil)
    }
}

// MARK: - UITableViewDelegate
extension NoteEditTableViewController {

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let type = dataSource.itemIdentifier(for: indexPath)

        switch type {
        case .tags:
            guard let currentTags = (tableView.cellForRow(at: indexPath) as? NoteTagEditTableViewCell)?.getTags() else { return }
            let tagEditViewController = NoteEditTagSelectionTableViewController(currentTags: currentTags)
            tagEditViewController.delegate = self
            show(tagEditViewController, sender: nil)
        case .folder:
            let folderSelectionViewController = FolderSelectionTableViewController(startingFolderID: noteToEdit?.folderID, excludedFolders: nil)
            folderSelectionViewController.onSelected = { [weak self] folder in
                guard let self = self else { return }
                guard let folder = folder else { return }
                guard let indexPath = self.dataSource.indexPath(for: .folder(folderID: self.noteToEdit?.folderID)) else { return }
                guard let cell = self.tableView.cellForRow(at: indexPath) as? NoteEditFolderSelectionTableViewCell else { return }
                cell.configure(withFolder: folder)
                self.validateInputs()
                self.updateUI()
            }
            show(folderSelectionViewController, sender: nil)
        default:
            break
        }
    }
}

// MARK: - NoteEditTagSelectionViewControllerDelegate
extension NoteEditTableViewController: NoteEditTagSelectionViewControllerDelegate {
    func tagSelectionViewController(_ controller: NoteEditTagSelectionTableViewController, didUpdateSelectedTags tags: [String]) {
        guard let indexPath = dataSource.indexPath(for: .tags(currentTags: noteToEdit?.tags)) else { return }
        guard let cell = tableView.cellForRow(at: indexPath) as? NoteTagEditTableViewCell else { return }
        cell.configure(withTags: tags)
        validateInputs()
        updateUI()
    }
}
