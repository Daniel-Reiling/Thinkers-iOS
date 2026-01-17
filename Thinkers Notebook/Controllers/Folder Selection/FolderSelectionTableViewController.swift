//
//  FolderSelectionTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/19/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class FolderSelectionTableViewController: BaseTableViewController {

    // MARK: - Types
    enum Section {
        case main
    }

    enum Cell: Hashable {
        case noFolder
        case folder(expandableFolder: ExpandableFolder)
    }

    class ExpandableFolder: Hashable {

        var folder: ThinkersFolder
        var subfolders: [ExpandableFolder]
        var parentFolder: ExpandableFolder?
        var isExpanded: Bool
        var depth: Int

        init(folder: ThinkersFolder, subfolders: [ExpandableFolder], parentFolder: ExpandableFolder?, isExpanded: Bool, depth: Int) {
            self.folder = folder
            self.subfolders = subfolders
            self.parentFolder = parentFolder
            self.isExpanded = isExpanded
            self.depth = depth
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(folder.documentID)
        }

        static func == (lhs: ExpandableFolder, rhs: ExpandableFolder) -> Bool {
            return lhs.folder.documentID == rhs.folder.documentID
        }
    }

    // MARK: - UI
    private lazy var cancelButton = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(onCancel))
    private lazy var doneButton = UIBarButtonItem(title: "Select", style: .done, target: self, action: #selector(onDone))

    // MARK: - Public Properties
    var onSelected: ((ThinkersFolder?) -> Void)?

    // MARK: - Private Properties
    private var folders: [ThinkersFolder] = [] {
        didSet {
            updatedOnce = true
            expandableFolders = getSectionsFromFolders()
        }
    }

    private var expandableFolders: [ExpandableFolder] = [] {
        didSet {
            expandSectionsForStartingFolder()
            updateUI(animated: shouldAnimateChanges)
            shouldAnimateChanges = true
        }
    }

    private var dataSource: UITableViewDiffableDataSource<Section, Cell>!
    private var observerRegistrations: [ObserverRegistration] = []
    private var shouldAnimateChanges = false
    private var firstLoad = true
    private var startingFolderID: String?
    private var selectedFolder: ThinkersFolder?
    private var updatedOnce = false
    private var excludedFolders: [String]?

    private var shouldShowMainScreenOption = false

    // MARK: - Initializers
    init(startingFolderID: String? = nil, excludedFolders: [ThinkersFolder]?, shouldShowMainScreenOption: Bool = false) {
        self.shouldShowMainScreenOption = shouldShowMainScreenOption
        self.startingFolderID = startingFolderID
        self.excludedFolders = excludedFolders?.map({ $0.documentID })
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
        configureDataSource()
        loadFolders()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = "Select Folder"

        // Only show cancel button when presented modally....
        if isModal {
            navigationItem.leftBarButtonItem = cancelButton
        }

        doneButton.isEnabled = true
        navigationItem.rightBarButtonItem = doneButton
    }

    private func setupTableView() {
        tableView.register(cellType: FolderSelectionTableViewCell.self)
        tableView.register(cellType: NoFolderTableViewCell.self)
    }

    private func loadFolders() {
        cancellables.append(
            Server.mainViewModel.$folders.sink(receiveValue: { [weak self] folders in
                guard let self = self else { return }
                if !self.updatedOnce {
                    self.folders = folders.filter({ [weak self] in
                        guard let self = self else { return false }
                        return !(self.excludedFolders?.contains($0.documentID) ?? false)
                    })
                }
            })
        )
    }

    private func validateInputs() {
        doneButton.isEnabled = true
    }

    private func getSectionsFromFolders() -> [ExpandableFolder] {

        let topLevelFolders = folders.filter({ $0.parentID == nil })

        var expandableFolders: [ExpandableFolder] = []

        for folder in topLevelFolders {
            expandableFolders.append(createSection(forFolder: folder, parentFolder: nil, atDepth: 0))
        }

        return expandableFolders
    }

    private func createSection(forFolder folder: ThinkersFolder, parentFolder: ExpandableFolder?, atDepth depth: Int) -> ExpandableFolder {

        let expandableFolder = ExpandableFolder(folder: folder, subfolders: [], parentFolder: parentFolder, isExpanded: false, depth: depth)
        let subFolders = folders.filter({ $0.parentID == folder.documentID })

        for subFolder in subFolders {
            expandableFolder.subfolders.append(createSection(forFolder: subFolder, parentFolder: expandableFolder, atDepth: depth + 1))
        }

        return expandableFolder
    }

    private func printSections() {

        print("Starting to print sections")

        for section in expandableFolders {
            printSection(section)
        }

    }

    private func printSection(_ section: ExpandableFolder) {
        for _ in 0..<section.depth {
            print(".", terminator: "")
        }

        print(section.folder.name)

        for subSection in section.subfolders {
            printSection(subSection)
        }
    }

    private func allExpandableFolders() -> [ExpandableFolder] {
        var sections: [ExpandableFolder] = []
        for section in expandableFolders {
            sections.append(contentsOf: getSection(section, list: []))
        }
        return sections
    }

    private func getSection(_ section: ExpandableFolder, list: [ExpandableFolder]) -> [ExpandableFolder] {
        var newList = list
        newList.append(section)
        for subSection in section.subfolders {
            newList.append(contentsOf: listSection(subSection, list: []))
        }
        return newList
    }

    private func convertSectionsIntoList() -> [ExpandableFolder] {
        var sections: [ExpandableFolder] = []
        for section in expandableFolders {
            sections.append(contentsOf: listSection(section, list: []))
        }
        return sections
    }

    private func listSection(_ section: ExpandableFolder, list: [ExpandableFolder]) -> [ExpandableFolder] {

        var newList = list
        newList.append(section)

        if section.isExpanded {
            for subSection in section.subfolders {
                newList.append(contentsOf: listSection(subSection, list: []))
            }
        }

        return newList
    }

    private func printFlatList() {
        print("Printing flat list")
        let flatList = convertSectionsIntoList()
        for item in flatList {
            for _ in 0..<item.depth {
                print(".", terminator: "")
            }
            print(item.folder.name)
        }
    }

    private func expandSectionsForStartingFolder() {

        guard let start = startingFolderID else {
            return
        }

        if firstLoad {
            guard let expandableFolder = allExpandableFolders().first(where: { $0.folder.documentID == start }) else {
                return
            }

            selectedFolder = expandableFolder.folder

            expand(expandableFolder)
        }
        firstLoad = false
    }

    func toggleExpanded(forFolder folder: ThinkersFolder) -> Bool {

        guard let expandableFolder = allExpandableFolders().first(where: { $0.folder.documentID == folder.documentID }) else {
            return false
        }
        expandableFolder.isExpanded.toggle()
        if expandableFolder.isExpanded == false {
            for section in expandableFolder.subfolders {
                collapse(section)
            }
        }
        updateUI()
        return expandableFolder.isExpanded
    }

    func expand(_ section: ExpandableFolder) {
        section.isExpanded = true
        if let parent = section.parentFolder {
            expand(parent)
        }
    }

    func collapse(_ section: ExpandableFolder) {
        section.isExpanded = false
        for subSection in section.subfolders {
            collapse(subSection)
        }
    }

    // MARK: - Handlers
    @objc func onCancel() {
        dismiss(animated: true, completion: nil)
    }

    @objc func onDone() {
        onSelected?(selectedFolder)

        // Pop if pushed..
        if isModal {
            dismiss(animated: true, completion: nil)
            return
        }

        // Dismiss if presented..
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - UITableViewDataSource
extension FolderSelectionTableViewController {

    private func configureDataSource() {
        dataSource = UITableViewDiffableDataSource<Section, Cell>(tableView: tableView, cellProvider: { [weak self] (tableView, indexPath, cellType) -> UITableViewCell? in
            guard let self = self else { return nil }

            switch cellType {
            case .noFolder:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: NoFolderTableViewCell.self)
                cell.textLabel?.text = "Main Screen"
                return cell
            case .folder(let expandableFolder):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: FolderSelectionTableViewCell.self)
                cell.configure(withExpandableFolder: expandableFolder)
                cell.isSelected = expandableFolder.folder.documentID == self.selectedFolder?.documentID
                return cell
            }
        })
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44.0
    }

    private func updateUI(animated: Bool = true) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Cell>()
        let flatList = convertSectionsIntoList()
        snapshot.appendSections([.main])
        let items = flatList
        let firstCells: [Cell] = shouldShowMainScreenOption ? [.noFolder] : []
        let cells: [Cell] =  firstCells + items.map({ Cell.folder(expandableFolder: $0) })
        snapshot.appendItems(cells)
        dataSource.apply(snapshot, animatingDifferences: animated, completion: nil)
    }
}

// MARK: - UITableViewDelegate
extension FolderSelectionTableViewController {

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let cell = dataSource.itemIdentifier(for: indexPath) else { return }

        switch cell {
        case .noFolder:
            break
        case .folder(let expandableFolder):
            selectedFolder = expandableFolder.folder
            let isExpanded = toggleExpanded(forFolder: expandableFolder.folder)
            if let cell = tableView.cellForRow(at: indexPath) as? FolderSelectionTableViewCell {
                if expandableFolder.subfolders.count > 0 {
                    cell.setExpanded(isExpanded)
                }
            }
            validateInputs()
        }
    }
}

extension UIViewController {
    var isModal: Bool {
        if let index = navigationController?.viewControllers.firstIndex(of: self), index > 0 {
            return false
        } else if presentingViewController != nil {
            return true
        } else if navigationController?.presentingViewController?.presentedViewController == navigationController {
            return true
        } else if tabBarController?.presentingViewController is UITabBarController {
            return true
        } else {
            return false
        }
    }
}
