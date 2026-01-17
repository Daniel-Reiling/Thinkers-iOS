//
//  FolderViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import UIKit
import SafariServices

class FolderViewController: BaseViewController {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.interfaceListMode, defaultValue: false)
        static var interfaceListMode: Bool
    }

    // MARK: - Types
    enum Section {
        case main
    }

    struct Cell: Hashable {

        var item: FolderDisplayable

        func hash(into hasher: inout Hasher) {
            hasher.combine(item.documentID)
        }

        static func == (lhs: FolderViewController.Cell, rhs: FolderViewController.Cell) -> Bool {
            lhs.item.documentID == rhs.item.documentID
        }
    }

    // MARK: - UI
    private lazy var headerView = FolderHeaderView()
    private var headerViewTopConstraint: NSLayoutConstraint!

    private lazy var navigationBarBlurredBackground: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        let bottomSeparator = UIView()
        bottomSeparator.backgroundColor = .separator
        blurView.contentView.addSubview(bottomSeparator)
        bottomSeparator.addConstraintFromLeft(0, toRight: 0)
        bottomSeparator.addConstraintFromBottom(0)
        bottomSeparator.addConstraintHeight(0.25)
        blurView.alpha = 0.0
        return blurView
    }()

    private lazy var navigationBarColoredBackground: UIView = {
        return UIView()
    }()

    private lazy var emptyFolderLabel: UILabel = {
        let label = UILabel()
        label.text = "Empty Folder"
        label.font = UIFont.preferredFont(for: .headline, weight: .regular)
        label.textColor = .secondaryLabel
        label.isHidden = true
        return label
    }()

    // MARK: - Private Properties
    private var folderViewModel: FolderViewModel!
    private var mainFolderViewModel: MainFolderViewModel!

    private var folder: ThinkersFolder
    private var folders: [ThinkersFolder] = []
    private var notes: [ThinkersNote] = []

    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, Cell>!
    private var layoutProvider = FolderLayouts()
    private var topBarAnimator: UIViewPropertyAnimator!

    private var shouldAnimateUpdates = false
    private var hasSyncedItemCount = false

    private var isMainFolder: Bool {
        return folderViewModel == nil
    }

    // MARK: - Initializers
    init(folder: ThinkersFolder?) {

        if let folder = folder {
            self.folderViewModel = FolderViewModel(folder: folder)
            self.folder = folder
        } else {
            self.mainFolderViewModel = MainFolderViewModel()
            self.folder = mainFolderViewModel.folder
        }

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Not Implemented")
    }

    deinit {
        disposeOfAnimator()
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupCollectionView()
        setupHeaderView()
        setupUI()
        setupTopBarAnimator()
        configureDateSource()
        updateHeaderView()
        loadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController?.navigationBar.tintColor = .white
        setupTopBarAnimator()
        runCalculationForBlurringNavigationBar()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        shouldAnimateUpdates = false
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        shouldAnimateUpdates = true
        touchFolder()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerView.setTopSpace(view.safeAreaInsets.top)

        var height = view.safeAreaInsets.top
        if let navBarTop = navigationController?.navigationBar.frame.origin.y,
           let navBarHeight = navigationController?.navigationBar.frame.height {
            height = navBarTop + navBarHeight
        }

        navigationBarBlurredBackground.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: height)
        navigationBarColoredBackground.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: height)
    }

    // MARK: - Public Methods
    func getFolder() -> ThinkersFolder? {
        return isMainFolder ? nil : folder
    }

    // MARK: - Private Methods
    private func setupNavbar(for editing: Bool = false) {

        let clearAppearance = UINavigationBarAppearance()
        clearAppearance.configureWithTransparentBackground()
        navigationItem.standardAppearance = clearAppearance

        navigationItem.largeTitleDisplayMode = .never

        if !isMainFolder {
            if #available(iOS 14.0, *) {
                let menuButton = UIBarButtonItem(title: nil, image: UIImage(systemName: "ellipsis.circle"), menu: editingMenu())
                navigationItem.rightBarButtonItem = menuButton
            } else {
                let optionsBarButtonItem = UIBarButtonItem(image: UIImage(systemSymbol: .ellipsis), style: .plain, target: self, action: #selector(displayFolderOptions))
                let editBarButtonItem = UIBarButtonItem(barButtonSystemItem: .compose, target: self, action: #selector(onEdit))
                let shareBarButtonItem = UIBarButtonItem(image: UIImage(systemSymbol: .squareAndArrowUp), style: .plain, target: self, action: #selector(onShare))
                navigationItem.rightBarButtonItems = [shareBarButtonItem, editBarButtonItem, optionsBarButtonItem]
            }
        }
    }

    private func setupCollectionView() {
        collectionView = UICollectionView(frame: CGRect.zero, collectionViewLayout: layoutProvider.getCurrentLayout())

        collectionView.delegate = self
        collectionView.alwaysBounceVertical = true
        collectionView.backgroundColor = .clear
        collectionView.contentInsetAdjustmentBehavior = .never

        collectionView.register(cellType: FolderGridCollectionViewCell.self)
        collectionView.register(cellType: FolderListCollectionViewCell.self)

        collectionView.register(cellType: NoteGridCollectionViewCell.self)
        collectionView.register(cellType: NoteListCollectionViewCell.self)
    }

    private func setupHeaderView() {
        headerView.delegate = self
        headerView.onInsetUpdate = { [weak self] newInset in
            self?.collectionView?.contentInset = UIEdgeInsets(top: newInset, left: 0, bottom: 60, right: 0)
        }
    }

    private func setupTopBarAnimator() {
        disposeOfAnimator()
        topBarAnimator = UIViewPropertyAnimator(duration: 1.0, curve: .linear, animations: { [weak self] in
            self?.navigationBarBlurredBackground.alpha = 1.0
        })
        topBarAnimator.fractionComplete = 0.0
    }

    private func disposeOfAnimator() {
        topBarAnimator?.stopAnimation(true)
        topBarAnimator?.finishAnimation(at: .start)
        topBarAnimator = nil
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(collectionView)
        collectionView.addConstraintFromTop(0)
        collectionView.addConstraint(fromLeft: 0, toRight: 0)
        collectionView.addConstraintFromBottom(0)

        view.addSubview(headerView)
        headerViewTopConstraint = headerView.addConstraintFromTop(0)
        headerView.addConstraint(fromLeft: 0, toRight: 0)

        view.addSubview(navigationBarBlurredBackground)
        view.addSubview(navigationBarColoredBackground)

        view.addSubview(emptyFolderLabel)
        emptyFolderLabel.addConstraintCenteringXY()
    }

    private func touchFolder() {
        if !isMainFolder {
            Server.update.touchFolder(folder.documentID)
        }
    }

    private func editingMenu() -> UIMenu {
        UIMenu(title: "", children: [
            UIMenu(title: "", options: .displayInline, children: [
                UIAction(title: "Share", image: UIImage(systemName: "square.and.arrow.up"), handler: { [weak self] _ in self?.shareFolder() }),
                UIAction(title: "Edit Folder", image: UIImage(systemName: "square.and.pencil"), handler: { [weak self] _ in self?.onEdit() }),
                UIAction(title: "New Subfolder", image: UIImage(systemName: "folder"), handler: { [weak self] _ in self?.onAdd() }),
                UIAction(title: "New Note", image: UIImage(systemName: "doc"), handler: { [weak self] _ in self?.onAddNote() })
            ]),
            UIMenu(title: "", image: nil, options: .displayInline, children: [
                UIAction(title: "Delete Folder", image: UIImage(systemName: "trash"), attributes: .destructive, handler: { [weak self] _ in self?.deleteFolder()})
            ])
        ])
    }

    private func confirmDeletingOf(item: Cell) {

        let message = item.item.isFolder ? Strings.Main.deleteFolderConfirmation : Strings.Main.deleteNoteConfirmation
        let confirmAction = UIAlertController(title: "Confirm",
                                              message: message,
                                              preferredStyle: UIAlertController.Style.actionSheet)
        confirmAction.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: { _ in
            if let folder = item.item as? ThinkersFolder {
                Server.update.removeFolder(folder)
            } else if let note = item.item as? ThinkersNote {
                Server.update.removeNote(note)
            }
        }))
        confirmAction.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        present(confirmAction, animated: true, completion: nil)
    }

    private func loadData() {

        if let folderViewModel = folderViewModel {
            cancellables.append(
                folderViewModel.$folder.sink { [weak self] folder in
                    guard let self = self else { return }
                    self.folder = folder
                    self.headerView.configure(withFolder: folder)
                }
            )

            cancellables.append(
                folderViewModel.$folders.sink { [weak self] folders in
                    guard let self = self else { return }
                    self.folders = folders
                    self.updateUI(animated: self.shouldAnimateUpdates)
                }
            )

            cancellables.append(
                folderViewModel.$notes.sink { [weak self] notes in
                    guard let self = self else { return }
                    self.notes = notes
                    self.updateUI(animated: self.shouldAnimateUpdates)
                }
            )
        } else if let mainFolderViewModel = mainFolderViewModel {
            cancellables.append(
                mainFolderViewModel.$notes.sink { [weak self] notes in
                    guard let self = self else { return }
                    self.notes = notes
                    self.updateUI(animated: self.shouldAnimateUpdates)
                }
            )
        }
    }

    private func openSharedFolderURL() {
        guard let url = folder.shareableURL else {
            Logger.log(level: .warn, "Could not open sharable folder link for folder \(folder.documentID)")
            return
        }
        openWebURL(url)
    }

    private func shareFolder() {
        guard let url = folder.shareableURL else {
            Logger.log(level: .warn, "Could not open sharable folder link for folder \(folder.documentID)")
            return
        }
        Logger.event(.sharingFolderShareInitiated)
        shareItems([url]) { successful in
            if successful {
                Logger.event(.sharingFolderShared)
            }
        }
    }

    private func confirmSharedStateToggle(_ isShared: Bool) {

        if isShared {

            // Confirm the user wants to share everything in the folder
            let alertController = UIAlertController(title: "Are you sure?", message: "Do you want to share this folder and all its contents?", preferredStyle: .actionSheet)
            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: { [weak self] _ in
                guard let self = self else { return }
                self.headerView.sharedSwitch.setOn(false, animated: true)
            })
            let stopSharingAction = UIAlertAction(title: "Start Sharing", style: .default) { [weak self] _ in
                guard let self = self else { return }
                Server.update.setFolderIsShared(folder: self.folder, toValue: true)
            }
            alertController.addActions(actions: [cancelAction, stopSharingAction])
            present(alertController, animated: true, completion: nil)
        } else {

            // Confirm the user wants to stop sharing everything in the folder
            let alertController = UIAlertController(title: "Are you sure?", message: "Do you want to stop sharing this folder and all its contents?", preferredStyle: .actionSheet)
            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: { [weak self] _ in
                guard let self = self else { return }
                self.headerView.sharedSwitch.setOn(true, animated: true)
            })
            let stopSharingAction = UIAlertAction(title: "Stop Sharing", style: .default) { [weak self] _ in
                guard let self = self else { return }
                Server.update.setFolderIsShared(folder: self.folder, toValue: false)
            }
            alertController.addActions(actions: [cancelAction, stopSharingAction])
            present(alertController, animated: true, completion: nil)
        }

    }

    private func moveItems(forFolder folder: ThinkersFolder) {
        let folderSelectionViewController = FolderSelectionTableViewController(startingFolderID: folder.documentID, excludedFolders: nil)
        folderSelectionViewController.onSelected = { destination in
            guard let destination = destination else { return }
            Server.update.moveItems(fromFolder: folder, toFolder: destination)
        }
        present(folderSelectionViewController.withDefaultNavigationController, animated: true, completion: nil)
    }

    private func move(_ folder: ThinkersFolder) {
        let folderSelectionViewController = FolderSelectionTableViewController(startingFolderID: folder.documentID, excludedFolders: [folder], shouldShowMainScreenOption: true)
        folderSelectionViewController.onSelected = { destination in
            Server.update.move(folder, toFolder: destination)
        }
        present(folderSelectionViewController.withDefaultNavigationController, animated: true, completion: nil)
    }

    private func move(_ note: ThinkersNote) {
        let folderSelectionViewController = FolderSelectionTableViewController(startingFolderID: note.folderID, excludedFolders: nil)
        folderSelectionViewController.onSelected = { destination in
            guard let destination = destination else { return }
            Server.update.move(note, toFolder: destination)
        }
        present(folderSelectionViewController.withDefaultNavigationController, animated: true, completion: nil)
    }

    private func editFolder(_ folder: ThinkersFolder) {
        let folderEditViewController = FolderEditViewController(folderToEdit: folder, parentFolderID: nil).withBaseNavigationController
        present(folderEditViewController, animated: true, completion: nil)
    }

    private func editNote(_ note: ThinkersNote) {
        let noteEditViewController = NoteEditTableViewController(noteToEdit: note).withBaseNavigationController
        present(noteEditViewController, animated: true, completion: nil)
    }

    private func deleteFolder() {
        let alertController = UIAlertController(title: "Confirm", message: "Deleting this folder will delete all subnotes and subfolders.", preferredStyle: .actionSheet)
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        let stopSharingAction = UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            Server.update.removeFolder(self.folder)
            self.navigationController?.popViewController(animated: true)
        }
        alertController.addActions(actions: [cancelAction, stopSharingAction])
        present(alertController, animated: true, completion: nil)
    }

    // MARK: - Handlers
    @objc func onEdit() {
        let folderEditViewController = FolderEditViewController(folderToEdit: folder, parentFolderID: nil)
        let folderEditorNavController = BaseNavigationController(rootViewController: folderEditViewController)
        present(folderEditorNavController, animated: true, completion: nil)
    }

    @objc func displayFolderOptions() {
        let folderOptions = UIAlertController(title: nil, message: nil, preferredStyle: UIAlertController.Style.actionSheet)

        folderOptions.addAction(UIAlertAction(title: "New Subfolder", style: .default, handler: { (_: UIAlertAction!) in
            self.onAdd()
        }))

        folderOptions.addAction(UIAlertAction(title: "New Note", style: .default, handler: { (_: UIAlertAction!) in
            self.onAddNote()
        }))

        let sharedToogleTitle = folder.isShared ? "Stop Sharing": "Start Sharing"
        folderOptions.addAction(UIAlertAction(title: sharedToogleTitle, style: .default, handler: { [weak self] (_: UIAlertAction!) in
            guard let self = self else { return }
            let newState = !self.folder.isShared
            Server.update.setFolderIsShared(folderID: self.folder.documentID, toValue: newState)
        }))

        folderOptions.addAction(UIAlertAction(title: "Delete Folder", style: .destructive, handler: { [weak self] (_: UIAlertAction!) in
            guard let self = self else { return }
            self.deleteFolder()
        }))

        folderOptions.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))

        present(folderOptions, animated: true, completion: nil)
    }

    @objc func onAdd() {
        let newFolderViewController = FolderEditViewController(folderToEdit: nil, parentFolderID: folder.documentID).withBaseNavigationController
        present(newFolderViewController, animated: true, completion: nil)
    }

    @objc func onAddNote() {
        captureMenu(with: folder)
    }

    @objc func onShare() {
        if folder.isShared {
            shareFolder()
        } else {
            let alertController = UIAlertController(title: "Are you sure?", message: "Do you want to share this folder and all of it's contents?", preferredStyle: .actionSheet)
            let cancelAction = UIAlertAction(title: Strings.Note.cancel, style: .cancel, handler: nil)
            let deleteAction = UIAlertAction(title: "Start Sharing", style: .default) { [weak self] _ in
                guard let self = self else { return }
                Server.update.setFolderIsShared(folder: self.folder, toValue: true)
                self.shareFolder()
            }
            alertController.addActions(actions: [cancelAction, deleteAction])
            present(alertController, animated: true, completion: nil)
        }
    }
}

// MARK: - UICollectionViewDataSource
extension FolderViewController {

    func configureDateSource() {

        dataSource = UICollectionViewDiffableDataSource<Section, Cell>(collectionView: collectionView, cellProvider: { (collectionView, indexPath, cell) -> UICollectionViewCell? in

            // Grid
            if !Constants.interfaceListMode {

                if let folderItem = cell.item as? ThinkersFolder {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: FolderGridCollectionViewCell.self)
                    cell.configure(withFolder: folderItem)
                    return cell
                }

                if let noteItem = cell.item as? ThinkersNote {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: NoteGridCollectionViewCell.self)
                    cell.configure(withNote: noteItem)
                    return cell
                }
            }

            // List
            if Constants.interfaceListMode {

                if let folderItem = cell.item as? ThinkersFolder {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: FolderListCollectionViewCell.self)
                    cell.configure(withFolder: folderItem)
                    return cell
                }

                if let noteItem = cell.item as? ThinkersNote {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: NoteListCollectionViewCell.self)
                    cell.configure(withNote: noteItem)
                    return cell
                }
            }

            return nil
        })
    }

    func updateUI(animated: Bool) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Cell>()
        snapshot.appendSections([.main])
        var allItems: [FolderDisplayable] = folders + notes
        allItems.sort(by: { $0.created > $1.created })
        let items = allItems.map({ Cell(item: $0) })
        snapshot.appendItems(items)
        dataSource.apply(snapshot, animatingDifferences: animated, completion: nil)
        emptyFolderLabel.isHidden = !items.isEmpty

        if !isMainFolder {
            Server.update.updateItemCount(forFolder: folder, itemCount: items.count)
            hasSyncedItemCount = true
        }
    }

    func updateHeaderView() {

        // Set up navbar background
        if folder.backgroundImageURL != nil {
            navigationBarColoredBackground.isHidden = true
            navigationBarBlurredBackground.isHidden = false
        } else {
            navigationBarColoredBackground.isHidden = false
            navigationBarBlurredBackground.isHidden = true
            navigationBarColoredBackground.backgroundColor = folder.backgroundColor?.uiColor() ?? .systemBackground
        }

        if folderViewModel != nil {
            headerView.configure(withFolder: folder)
        } else {
            headerView.configureForMainFolder()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.headerView.checkOffset()
            }
        }
    }
}

// MARK: - UICollectionViewDelegate
extension FolderViewController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let cell = dataSource.itemIdentifier(for: indexPath) else { return }
        if let folder = cell.item as? ThinkersFolder {
            show(FolderViewController(folder: folder), sender: nil)
        } else if let note = cell.item as? ThinkersNote {
            show(NoteViewController(note: note), sender: nil)
        }
    }

    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {

        guard let item = dataSource.itemIdentifier(for: indexPath) else { return nil }

        if let folder = item.item as? ThinkersFolder {

            let previewProvider: () -> UIViewController? = {
                return FolderContextPreviewViewController(folder)
            }

            let configuration = UIContextMenuConfiguration(identifier: indexPath as NSCopying, previewProvider: previewProvider) { [weak self] (_) -> UIMenu? in

                let editAction = UIAction(title: "Edit", image: UIImage(systemSymbol: .squareAndPencil)) { [weak self] _ in
                    self?.editFolder(folder)
                }

                let moveAction = UIAction(title: "Move", image: UIImage(systemName: "folder")) { _ in
                    self?.move(folder)
                }

                let deleteAction = UIAction(title: Strings.Main.delete, image: UIImage(systemSymbol: .trash), identifier: nil, discoverabilityTitle: nil, attributes: .destructive) { _ in
                    self?.confirmDeletingOf(item: item)
                }

                let editMenu = UIMenu(title: "", options: .displayInline, children: [editAction, moveAction])
                let deleteMenu = UIMenu(title: "", options: .displayInline, children: [deleteAction])

                return UIMenu(title: "", children: [editMenu, deleteMenu])
            }
            return configuration

        } else if let note = item.item as? ThinkersNote {

            let previewProvider: () -> UIViewController? = {
                if let imageName = note.imageThumbnailPath, let image = ImageTools.getImageFromDocuments(withName: imageName) {
                    return ContextPreviewViewController(forItem: note, image: image)
                } else {
                    return nil
                }
            }

            let configuration = UIContextMenuConfiguration(identifier: indexPath as NSCopying, previewProvider: previewProvider) { [weak self] (_) -> UIMenu? in

                let editAction = UIAction(title: "Edit", image: UIImage(systemSymbol: .squareAndPencil)) { [weak self] _ in
                    self?.editNote(note)
                }

                let moveAction = UIAction(title: "Move", image: UIImage(systemName: "folder")) { [weak self] _ in
                    self?.move(note)
                }

                let deleteAction = UIAction(title: Strings.Main.delete, image: UIImage(systemSymbol: .trash), identifier: nil, discoverabilityTitle: nil, attributes: .destructive) { _ in
                    self?.confirmDeletingOf(item: item)
                }

                let editMenu = UIMenu(title: "", options: .displayInline, children: [editAction, moveAction])
                let deleteMenu = UIMenu(title: "", options: .displayInline, children: [deleteAction])

                return UIMenu(title: "", children: [editMenu, deleteMenu])
            }
            return configuration
        }

        return nil
    }
}

// MARK: - FolderHeaderViewDelegate
extension FolderViewController: FolderHeaderViewDelegate {

    func folderHeaderView(_ folderHeaderView: FolderHeaderView, didChangeSharedState isShared: Bool) {
        self.confirmSharedStateToggle(isShared)
    }

    func folderHeaderViewDidSelectSharedLink(_ folderHeaderView: FolderHeaderView) {
        openSharedFolderURL()
    }
}

extension FolderViewController: UIScrollViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {

        let adjustedOffset = scrollView.contentOffset.y + scrollView.contentInset.top

        if adjustedOffset > 0 {
            // Scrolling up
            headerViewTopConstraint.constant = adjustedOffset * -1
            headerView.setHeightSpace(0)
        } else if adjustedOffset == 0 {
            // Sitting at default state
            headerViewTopConstraint.constant = 0
            headerView.setHeightSpace(0)
        } else {
            // Scrolling down past top (stretch header view)
            headerViewTopConstraint.constant = 0.0
            let positiveOffset = adjustedOffset * -1
            headerView.setHeightSpace(0 + positiveOffset)
        }

        runCalculationForBlurringNavigationBar()
    }

    func runCalculationForBlurringNavigationBar() {

        let adjustedOffset = collectionView.contentOffset.y + collectionView.contentInset.top
        let isScrolled = (adjustedOffset >= 5)

        let fractionComplete = (adjustedOffset) / 10.0
        topBarAnimator.fractionComplete = fractionComplete

        // Check dark mode
        if traitCollection.userInterfaceStyle == .light && folder.backgroundImageURL != nil {
            navigationController?.navigationBar.tintColor = (isScrolled) ? .label : .white
            statusBarStyle = isScrolled ? .darkContent : .lightContent
        } else {
            statusBarStyle = .lightContent
            navigationController?.navigationBar.tintColor = .white
        }

        setNeedsStatusBarAppearanceUpdate()
    }
}
