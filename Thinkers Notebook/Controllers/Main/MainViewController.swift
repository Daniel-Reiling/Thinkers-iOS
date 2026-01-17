//
//  MainViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AppTrackingTransparency
import FirebaseCrashlytics
import InstantSearchClient
import Kingfisher
import Purchases
import SwiftKeychainWrapper
import SwipeCellKit
import SwiftUI
import UIKit
import FirebaseAnalytics
import Mixpanel

class MainViewController: BaseViewController {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.interfaceListMode, defaultValue: false)
        static var interfaceListMode: Bool

        @UserDefault(GlobalConstants.UserDefaultKeys.hasShownWhatsNext, defaultValue: false)
        static var hasShownWhatsNext: Bool

        @UserDefault(GlobalConstants.UserDefaultKeys.hasShownInitialPaywall, defaultValue: false)
        static var hasShownInitialPaywall: Bool

        @UserDefault(GlobalConstants.UserDefaultKeys.largerThan6Folders, defaultValue: false)
        static var largerThanSixFolders: Bool
    }

    // MARK: - Types
    enum Section: Int {
        case folders
        case recents
        case nearby
    }

    struct Item: Hashable {

        var uid: String
        var content: FolderDisplayable! = nil

        /// Set to true of this item represents the main folder
        var isMainFolder: Bool = false

        /// Set to true if this item represents the map view
        var isMap: Bool = false

        func hash(into hasher: inout Hasher) {
            hasher.combine(uid)
        }

        static func == (lhs: Item, rhs: Item) -> Bool {
            lhs.uid == rhs.uid
        }
    }

    enum HeaderKind: String {
        case folders
        case recents
        case nearby
    }

    // MARK: - UI
    lazy var navbarBlurredBackground: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        return blurView
    }()

    var limitedTimeBannerView: LimitedOfferBannerView?

    var optionsMenuButton: UIBarButtonItem?

    // MARK: - Private Properties
    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, Item>!
    private var dataProvider = MainCollectionViewDataSource()
    private var layoutProvider = MainLayouts()
    private lazy var searchResultsController = SearchResultsController()
    private var shouldAnimateChanges = false

    private var collectionSections: [Section] = [.folders, .recents, .nearby] {
        didSet {
            collectionView.setCollectionViewLayout(layoutProvider.getMainLayout(sections: collectionSections), animated: true)
        }
    }

    private var linkedNote: String?

    // MARK: - Initializers
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()
    
        setupNavbar()
        setupCollectionView()
        setupUI()
        configureDateSource()
        loadData()

        fetchSearchToken()
        initializationSteps()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.navigationBar.tintColor = .label
        navigationController?.navigationBar.shadowImage = nil
        self.shouldAnimateChanges = true
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        checkToShowInitialPaywall()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.shouldAnimateChanges = false
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        var height = view.safeAreaInsets.top
        if let navBarTop = navigationController?.navigationBar.frame.origin.y,
           let navBarHeight = navigationController?.navigationBar.frame.height {
            height = navBarTop + navBarHeight
        }

        navbarBlurredBackground.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: height)
    }

    // MARK: - Public Methods
    func handleUniversalLink(to noteID: String) {
        let notes = Server.mainViewModel.notes
        if !notes.isEmpty {
            if let note = notes.first(where: { $0.documentID == noteID }) {
                navigationController?.popToViewController(self, animated: false)
                let noteViewController = NoteViewController(note: note)
                show(noteViewController, sender: nil)
            }
        }
    }

    func handleUniversalLinkForNewFolder() {
        createFolder()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        
        let backItem = UIBarButtonItem()
        backItem.title = Strings.Main.notes
        navigationItem.backBarButtonItem = backItem

        let logoImageView = UIImageView(image: UIImage(named: Asset.thinkersHeader.name))
        let logoBarButtonItem = UIBarButtonItem(customView: logoImageView)
        navigationItem.leftBarButtonItem = logoBarButtonItem

        let searchController = UISearchController(searchResultsController: searchResultsController)
        searchResultsController.delegate = self
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        navigationItem.hidesSearchBarWhenScrolling = false
        navigationItem.searchController = searchController

        if #available(iOS 14.0, *) {
            let settingsButton = UIBarButtonItem(title: nil, image: UIImage(systemName: "ellipsis.circle"), menu: updatedEditingMenu())
            navigationItem.rightBarButtonItem = settingsButton
            optionsMenuButton = settingsButton
        } else {
            let settingsButton = UIBarButtonItem(image: UIImage(systemName: "gearshape.fill"), style: .plain, target: self, action: #selector(onSettings))
            navigationItem.rightBarButtonItem = settingsButton
        }
    }

    private func updatedEditingMenu() -> UIMenu {

        let isGridView = !Constants.interfaceListMode

        let settingsMenuItem = UIAction(title: "Settings", image: UIImage(systemName: "gearshape"), handler: { [weak self] _ in self?.onSettings() })

        let gridMenuItem = isGridView ?
            UIAction(title: "Grid", image: UIImage(systemName: "square.grid.2x2"), state: .on) { [weak self] _ in self?.updateViewStyle(false)} :
            UIAction(title: "Grid", image: UIImage(systemName: "square.grid.2x2")) { [weak self] _ in self?.updateViewStyle(false) }

        let listMenuItem = !isGridView ?
            UIAction(title: "List", image: UIImage(systemName: "list.bullet"), state: .on) { [weak self] _ in self?.updateViewStyle(true)} :
            UIAction(title: "List", image: UIImage(systemName: "list.bullet")) { [weak self] _ in self?.updateViewStyle(true) }

        let sortType = dataProvider.sortType
        let ascending = dataProvider.sortingAscending

        let ascendingImage = ascending ? UIImage(systemName: "chevron.up") : UIImage(systemName: "chevron.down")

        let modifiedMenuItem = (sortType == .dateModified) ?
            UIAction(title: "Modified", image: ascendingImage, state: .on, handler: { [weak self] _ in self?.updateSorting(.dateModified) }) :
            UIAction(title: "Modified", handler: { [weak self] _ in self?.updateSorting(.dateModified) })

        let createdMenuItem = (sortType == .dateCreated) ?
            UIAction(title: "Created", image: ascendingImage, state: .on, handler: { [weak self] _ in self?.updateSorting(.dateCreated) }) :
            UIAction(title: "Created", handler: { [weak self] _ in self?.updateSorting(.dateCreated) })

        let nameMenuItem = (sortType == .name) ?
            UIAction(title: "Name", image: ascendingImage, state: .on, handler: { [weak self] _ in self?.updateSorting(.name) }) :
            UIAction(title: "Name", handler: { [weak self] _ in self?.updateSorting(.name) })

        return UIMenu(children: [
            settingsMenuItem,
            UIMenu(options: .displayInline, children: [
                gridMenuItem,
                listMenuItem
            ]),
            UIMenu(options: .displayInline, children: [
                createdMenuItem,
                modifiedMenuItem,
                nameMenuItem
            ])
        ])
    }

    private func setupCollectionView() {
        collectionView = UICollectionView(frame: CGRect.zero, collectionViewLayout: currentLayout())
        collectionView.backgroundColor = .systemBackground
        collectionView.alwaysBounceVertical = true
        collectionView.delegate = self

        collectionView.register(cellType: FolderGridCollectionViewCell.self)
        collectionView.register(cellType: NoteGridCollectionViewCell.self)

        collectionView.register(cellType: FolderListCollectionViewCell.self)
        collectionView.register(cellType: NoteListCollectionViewCell.self)

        collectionView.register(supplementaryViewType: GridHeaderCollectionViewCell.self, ofKind: HeaderKind.folders.rawValue)
        collectionView.register(supplementaryViewType: GridHeaderCollectionViewCell.self, ofKind: HeaderKind.recents.rawValue)
        collectionView.register(supplementaryViewType: GridHeaderCollectionViewCell.self, ofKind: HeaderKind.nearby.rawValue)

        collectionView.register(supplementaryViewType: ListHeaderCollectionViewCell.self, ofKind: HeaderKind.folders.rawValue)
        collectionView.register(supplementaryViewType: ListHeaderCollectionViewCell.self, ofKind: HeaderKind.recents.rawValue)
        collectionView.register(supplementaryViewType: ListHeaderCollectionViewCell.self, ofKind: HeaderKind.nearby.rawValue)

        collectionView.register(cellType: MapCollectionViewCell.self)
    }

    private func setupUI() {
        view.addSubview(collectionView)
        collectionView.addConstraintFill()
        view.addSubview(navbarBlurredBackground)
    }

    private func loadData() {

        dataProvider.onDataUpdated = { [weak self] in
            guard let self = self else { return }
            self.updateUI(animated: self.shouldAnimateChanges)
        }

        dataProvider.onFolderUpdate = { [weak self] in
            guard let self = self else { return }
            self.updateUI(animated: self.shouldAnimateChanges)
        }

        dataProvider.onNoteUpdate = { [weak self] in
            guard let self = self else { return }

            if let linkedNote = self.linkedNote {
                if let note = Server.mainViewModel.notes.first(where: { $0.documentID == linkedNote }) {
                    let noteViewController = NoteViewController(note: note)
                    self.show(noteViewController, sender: nil)
                }
            }

            self.updateUI(animated: self.shouldAnimateChanges)
        }

        dataProvider.startUpdating()
    }

    private func fetchSearchToken(completion: ((Result<String, Error>) -> Void)? = nil) {
        if let token = KeychainWrapper.standard.string(forKey: GlobalConstants.Keychain.algoliaToken(with: UserManager.userID)) {
            Logger.log(level: .info, "Found stored Agolia search token: \(token)")
            completion?(.success(token))
        } else {
            AuthenticationManager.shared.getSearchToken { result in
                switch result {
                case .success(let searchToken):
                    KeychainWrapper.standard.set(searchToken, forKey: GlobalConstants.Keychain.algoliaToken(with: UserManager.userID))
                    Logger.log(level: .info, "Fetched new Agolia search token: \(searchToken)")
                    completion?(.success(searchToken))
                case .failure(let error):
                    completion?(.failure(error))
                }
            }
        }
    }

    private func initializationSteps() {
        // Identify user with RevenueCat
        SubscriptionManager.identifyUser(UserManager.userID, completion: nil)
        
        // Identify user with Mixpanel
        Mixpanel.mainInstance().identify(distinctId: UserManager.userID)

        // Identify user with Firebase Crashlytics
        Crashlytics.crashlytics().setUserID(UserManager.userID)

        // Identify user with Firebase Analytics
        Analytics.setUserID(UserManager.userID)

        // Sync user settings with Firestore (e.g. subscription status)
        UserManager.syncUserSettings()

        // Preload kloudless auth token
        KloudlessAuth().preloadAuthToken()
        
        ReviewManager.shared.requestReview()
    }

    private func showItem(_ item: Item) {

        if item.isMainFolder {
            let mainFolderViewController = FolderViewController(folder: nil)
            show(mainFolderViewController, sender: nil)
            return
        }

        if let folder = item.content as? ThinkersFolder {
            let folderViewController = FolderViewController(folder: folder)
            show(folderViewController, sender: nil)
        }

        if let note = item.content as? ThinkersNote {
            let noteViewController = NoteViewController(note: note)
            show(noteViewController, sender: nil)
        }
    }

    private func checkToShowInitialPaywall() {

        SubscriptionManager.isSubscribed { [weak self] isSubscribed in
            guard let self = self else { return }

            if !isSubscribed && !MainViewController.Constants.hasShownInitialPaywall {

                let paywall = PaywallContentView(firstLaunch: true, onDismiss: { [weak self] in
                    self?.presentedViewController?.dismiss(animated: true, completion: nil)
                })
                let paywallHostingController = UIHostingController(rootView: paywall)
                paywallHostingController.modalPresentationStyle = .fullScreen
                self.present(paywallHostingController, animated: true, completion: nil)

                MainViewController.Constants.hasShownInitialPaywall = true
            }
        }
    }

    private func showMapViewController() {
        let mapViewController = MapViewController().withBaseNavigationController
        mapViewController.modalPresentationStyle = .fullScreen
        present(mapViewController, animated: true, completion: nil)
    }

    private func confirmDeletingOf(item: Item) {

        let message = ((item.content as? ThinkersFolder) != nil) ? Strings.Main.deleteFolderConfirmation : Strings.Main.deleteNoteConfirmation
        let confirmAction = UIAlertController(title: Strings.Main.confirm,
                                              message: message,
                                              preferredStyle: UIAlertController.Style.actionSheet)

        confirmAction.addAction(UIAlertAction(title: "Delete", style: .destructive, handler: { _ in
            if let folder = item.content as? ThinkersFolder {
                Server.update.removeFolder(folder)
            } else if let note = item.content as? ThinkersNote {
                Server.update.removeNote(note)
            }
        }))

        confirmAction.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_: UIAlertAction!) in
            print("Delete Canceled")
        }))

        present(confirmAction, animated: true, completion: nil)
    }

    private func moveItems(forFolder folder: ThinkersFolder) {
        let folderSelectionViewController = FolderSelectionTableViewController(startingFolderID: folder.documentID, excludedFolders: nil)
        folderSelectionViewController.onSelected = { destination in
            guard let destination = destination else { return }
            Server.update.moveItems(fromFolder: folder, toFolder: destination)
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

    private func updateSorting(_ sortingMethod: CollectionSortType) {
        dataProvider.setSortType(sortingMethod)
        updateUI(animated: true)
        updateOptionsMenu()
    }

    private func updateViewStyle(_ isList: Bool) {
        Constants.interfaceListMode = isList
        collectionView.setCollectionViewLayout(layoutProvider.getMainLayout(sections: collectionSections), animated: false)
        collectionView.reloadData()
        updateOptionsMenu()
    }

    private func updateOptionsMenu() {
        if #available(iOS 14.0, *) {
            optionsMenuButton?.menu = updatedEditingMenu()
        } else {
            // Fallback on earlier versions
        }
    }

    private func openMap() {
        let mapViewController = MapViewController()
        show(mapViewController, sender: nil)
    }

    private func createFolder() {
        let folderEditorController = FolderEditViewController().withBaseNavigationController
        present(folderEditorController, animated: true, completion: nil)
    }

    // MARK: - Handlers
    @objc func onSettings() {
        let settingsViewController = SettingsViewController().withBaseNavigationController
        settingsViewController.modalPresentationStyle = .fullScreen
        present(settingsViewController, animated: true, completion: nil)
    }
}

// MARK: - UICollectionViewDataSource
extension MainViewController {

    func configureDateSource() {

        dataSource = UICollectionViewDiffableDataSource<Section, Item>(collectionView: collectionView, cellProvider: { [weak self] (collectionView, indexPath, item) -> UICollectionViewCell? in
            guard let self = self else { return nil }

            // Handle map cell
            if item.isMap {
                let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: MapCollectionViewCell.self)
                cell.onOpenMap = { [weak self] in self?.openMap() }
                return cell
            }

            // Handle Main Folder
            if item.isMainFolder {
                if !Constants.interfaceListMode {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: FolderGridCollectionViewCell.self)
                    cell.configureAsMainFolder(self.dataProvider.mainFolderItemCount)
                    return cell
                } else {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: FolderListCollectionViewCell.self)
                    cell.configureAsMainFolder(self.dataProvider.mainFolderItemCount)
                    return cell
                }
            }

            // Gird Layout
            if !Constants.interfaceListMode {
                if let folder = item.content as? ThinkersFolder {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: FolderGridCollectionViewCell.self)
                    cell.configure(withFolder: folder)
                    return cell
                }

                if let note = item.content as? ThinkersNote {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: NoteGridCollectionViewCell.self)
                    cell.configure(withNote: note)
                    return cell
                }
            }

            // List Layout
            if Constants.interfaceListMode {
                if let folder = item.content as? ThinkersFolder {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: FolderListCollectionViewCell.self)
                    cell.configure(withFolder: folder)
                    cell.delegate = self
                    return cell
                }

                if let note = item.content as? ThinkersNote {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: NoteListCollectionViewCell.self)
                    cell.configure(withNote: note)
                    cell.delegate = self
                    return cell
                }
            }

            return nil
        })

        dataSource.supplementaryViewProvider = { [weak self] ( collectionView: UICollectionView, kind: String, indexPath: IndexPath) -> UICollectionReusableView? in

            guard let type = HeaderKind(rawValue: kind) else { return nil }

            if !Constants.interfaceListMode {
                let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, for: indexPath, viewType: GridHeaderCollectionViewCell.self)

                switch type {
                case .folders:
                    header.configure(title: Strings.Main.folders, buttonTitle: Strings.Main.new, withSeperator: false)
                    header.buttonHandler = { [weak self] in
                        guard let self = self else { return }
                        self.createFolder()
                    }
                case .recents:
                    header.configure(title: Strings.Main.recent, buttonTitle: nil, withSeperator: true)
                case .nearby:
                    header.configure(title: "My Nearby Notes", buttonTitle: nil, withSeperator: true)
                }
                return header
            }

            if Constants.interfaceListMode {
                let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, for: indexPath, viewType: ListHeaderCollectionViewCell.self)

                switch type {
                case .folders:
                    header.configure(title: Strings.Main.folders, buttonTitle: Strings.Main.new, withSeperator: false)
                    header.buttonHandler = { [weak self] in
                        guard let self = self else { return }
                        self.createFolder()
                    }
                case .recents:
                    header.configure(title: Strings.Main.recent, buttonTitle: nil, withSeperator: true)
                case .nearby:
                    header.configure(title: "My Nearby Notes", buttonTitle: nil, withSeperator: true)
                }
                return header
            }
            return nil
        }
    }

    private func createBanner(with deadline: Date) {
        removeBanner()

        let banner = LimitedOfferBannerView()

        banner.configure(title: "40% Off All Features", subtitle: "Offer Expires: ", deadline: deadline)

        banner.translatesAutoresizingMaskIntoConstraints = false

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(openPaywall))
        banner.addGestureRecognizer(tapGesture)

        view.insertSubview(banner, aboveSubview: collectionView)
        NSLayoutConstraint.activate([
            banner.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            banner.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            banner.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)
        ])

        limitedTimeBannerView = banner
    }

    @objc func openPaywall() {
        let paywall = PaywallContentView(firstLaunch: true, onDismiss: { [weak self] in
            self?.presentedViewController?.dismiss(animated: true, completion: nil)
        })
        let paywallViewController = UIHostingController(rootView: paywall)
        paywallViewController.modalPresentationStyle = .fullScreen
        present(paywallViewController, animated: true, completion: nil)
    }
    
    private func removeBanner() {
        limitedTimeBannerView?.removeFromSuperview()
        limitedTimeBannerView = nil
    }

    func updateUI(animated: Bool) {

        // Show/hide Banner if needed
        if let deadline = dataProvider.limitedTimeOfferDeadline {
            createBanner(with: deadline)
            let topInset: CGFloat =  20
            collectionView.contentInset = UIEdgeInsets(top: topInset, left: 0, bottom: 0, right: 0)
        } else {
            removeBanner()
            collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        }

        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()

        let sortedFolders = dataProvider.mainFolders
        snapshot.appendSections([.folders])

        // Main Folder
        var mainFolderItem = Item(uid: "MAIN")
        mainFolderItem.isMainFolder = true
        snapshot.appendItems([mainFolderItem])

        // Folders
        let folderItems = sortedFolders.map({ Item(uid: $0.documentID, content: $0) })
        snapshot.appendItems(folderItems)

        // Recents
        let recentNotes = dataProvider.recentNotes
        if !recentNotes.isEmpty {
            snapshot.appendSections([.recents])
            snapshot.appendItems(recentNotes.map({ Item(uid: $0.documentID, content: $0) }), toSection: .recents)
        }

        // Nearby Notes
        snapshot.appendSections([.nearby])
        var mapItem = Item(uid: "mapView")
        mapItem.isMap = true
        snapshot.appendItems([mapItem], toSection: .nearby)

        // Add recents section if needed
        if !recentNotes.isEmpty {
            if !collectionSections.contains(.recents) {
                collectionSections = [.folders, .recents, .nearby]
            }
        }

        dataSource.apply(snapshot, animatingDifferences: animated)

        // Update layout if needed
        if recentNotes.isEmpty {
            if collectionSections.contains(.recents) {
                collectionSections.removeAll(where: { $0 == .recents })
            }
        }
    }
}

// MARK: - UICollectionViewDelegate
extension MainViewController: UICollectionViewDelegate {

    private func currentLayout() -> UICollectionViewLayout {
        layoutProvider.getMainLayout(sections: collectionSections)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
        showItem(item)
    }

    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {

        guard let item = dataSource.itemIdentifier(for: indexPath) else { return nil }

        if let folder = item.content as? ThinkersFolder {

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

        } else if let note = item.content as? ThinkersNote {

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

// MARK: - SwipeCollectionViewCellDelegate
extension MainViewController: SwipeCollectionViewCellDelegate {

    func collectionView(_ collectionView: UICollectionView, editActionsForItemAt indexPath: IndexPath, for orientation: SwipeActionsOrientation) -> [SwipeAction]? {
        guard orientation == .right else { return nil }
        let deleteAction = SwipeAction(style: .destructive, title: "Delete") { [weak self] (_, indexPath) in
            guard let self = self else { return }
            guard let item = self.dataSource.itemIdentifier(for: indexPath) else { return }
            self.confirmDeletingOf(item: item)
        }
        return [deleteAction]
    }
}

// MARK: - UISearchResultsUpdating
extension MainViewController: UISearchResultsUpdating {

    func updateSearchResults(for searchController: UISearchController) {

        guard let searchQuery = searchController.searchBar.text, !searchQuery.isEmpty
        else { return }

        DispatchQueue.main.asyncDebounce(target: self, after: 0.25) { [weak self] in
            self?.searchForNotes(searchQuery)
        }
    }

    func searchForNotes(_ searchQuery: String) {

        guard let searchToken = KeychainWrapper.standard.string(forKey: GlobalConstants.Keychain.algoliaToken(with: UserManager.userID)) else {

            // Fetch the search token and try the search again.
            fetchSearchToken { [weak self] (result) in
                guard let self = self else { return }

                switch result {
                case .failure(let error):
                    Logger.log(level: .error, "Could not fetch Agolia search token: \(error.localizedDescription)")
                case .success:
                    self.searchForNotes(searchQuery)
                }
            }

            return
        }

        let client = Client(appID: GlobalConstants.Algolia.appID, apiKey: searchToken)
        let index = client.index(withName: "Notes")

        let query = Query(query: searchQuery)
        index.search(query) { [weak self] content, error in

            guard error == nil else {
                print("Error: \(error?.localizedDescription ?? "")")
                return
            }

            guard let content = content else {
                print("Error: empty content in the response")
                return
            }

            if let hits = content["hits"] as? [[String: Any]] {
                let notes = hits.compactMap {
                    ThinkersNote.decode(
                        fromDict: $0,
                        documentID: $0["objectID"] as? String ?? ""
                    )
                }
                self?.searchResultsController.notes = notes
            }
        }
    }
}

// MARK: - SearchResultsControllerDelegate
extension MainViewController: SearchResultsControllerDelegate {
    func didSelect(item: SearchResultsController.Item) {
        let mainItem = Item(uid: item.uid, content: item.content, isMainFolder: false)
        showItem(mainItem)
    }
}
