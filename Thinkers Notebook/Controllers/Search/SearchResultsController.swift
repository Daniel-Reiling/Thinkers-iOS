//
//  SearchResultsController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 14/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

protocol SearchResultsControllerDelegate: AnyObject {
    func didSelect(item: SearchResultsController.Item)
}

class SearchResultsController: UIViewController {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.interfaceListMode, defaultValue: false)
        static var interfaceListMode: Bool
    }
    
    enum Section: Int {
        case notes
        case folders
    }
    
    enum HeaderKind: String {
        case notes
        case folders
    }
    
    struct Item: Hashable {

        var uid: String
        var content: FolderDisplayable
        
        func hash(into hasher: inout Hasher) {
            hasher.combine(uid)
        }
        
        static func == (lhs: Item, rhs: Item) -> Bool {
            lhs.uid == rhs.uid
        }
    }
    
    var notes = [ThinkersNote]() {
        didSet {
            updateUI(animated: true, with: notes)
        }
    }
    
    weak var delegate: SearchResultsControllerDelegate?
    
    internal var collectionView: UICollectionView!
    
    private(set) var dataSource: BaseDiffable<Section, Item>!
    private var layoutProvider = SearchLayout()
    
    var sortingViewHeightConstraint: NSLayoutConstraint?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupCollectionView()
        setupUI()
        configureDateSource()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        view.isHidden = false
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        notes.removeAll()
        collectionView.reloadData()
    }
    
    internal func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(collectionView)
        collectionView.addConstraintFill()
    }
    
    private func currentLayout() -> UICollectionViewLayout {
        layoutProvider.getLayout()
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
        collectionView.register(supplementaryViewType: GridHeaderCollectionViewCell.self, ofKind: HeaderKind.notes.rawValue)
        
        collectionView.register(supplementaryViewType: ListHeaderCollectionViewCell.self, ofKind: HeaderKind.folders.rawValue)
        collectionView.register(supplementaryViewType: ListHeaderCollectionViewCell.self, ofKind: HeaderKind.notes.rawValue)
    }
}

extension SearchResultsController: UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let item = dataSource.itemIdentifier(for: indexPath) else { return }
        delegate?.didSelect(item: item)
    }
    
    func configureDateSource() {
        
        dataSource = BaseDiffable<Section, Item>(collectionView: collectionView, cellProvider: { (collectionView, indexPath, item) -> UICollectionViewCell? in
            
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
                    return cell
                }
                
                if let note = item.content as? ThinkersNote {
                    let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: NoteListCollectionViewCell.self)
                    cell.configure(withNote: note)
                    return cell
                }
            }
            
            return nil
        })
        
        let emptyView = UILabel()
        emptyView.font = UIFont.boldSystemFont(ofSize: 17)
        emptyView.text = "No results"
        emptyView.textAlignment = .center
        emptyView.backgroundColor = .systemBackground
        dataSource.emptyView = emptyView
        dataSource.superView = view
        dataSource.constraintsSetup = { view in
            view.addConstraintFromTopSafeArea()
            view.addConstraintFromLeft(0, toRight: 0)
            view.addConstraintFromBottom(0, moveWithKeyboard: true)
        }
        
        dataSource.supplementaryViewProvider = { [weak self] ( collectionView: UICollectionView, kind: String, indexPath: IndexPath) -> UICollectionReusableView? in
            
            guard let type = HeaderKind(rawValue: kind) else { return nil }
            
            let title = "\(self?.notes.count ?? 0) Results"
            
            if !Constants.interfaceListMode {
                let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, for: indexPath, viewType: GridHeaderCollectionViewCell.self)

                switch type {
                case .folders:
                    header.configure(title: title, buttonTitle: Strings.Main.new, withSeperator: false)
                    header.buttonHandler = { [weak self] in
                        guard let self = self else { return }
                        let folderEditorController = FolderEditViewController().withBaseNavigationController
                        self.present(folderEditorController, animated: true, completion: nil)
                    }
                case .notes:
                    header.configure(title: title, buttonTitle: Strings.Main.seeAll, withSeperator: true)
                }

                return header
            }
            
            if Constants.interfaceListMode {
                let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, for: indexPath, viewType: ListHeaderCollectionViewCell.self)
                
                switch type {
                case .notes, .folders:
                    header.configure(title: title, buttonTitle: nil, withSeperator: false)
                    
                    return header
                }
            }
            
            return nil
        }
    }
    
    func updateUI(animated: Bool, with notes: [ThinkersNote]) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()

        if notes.count > 0 {
            snapshot.appendSections([.notes])
            snapshot.appendItems(notes.map({ Item(uid: $0.documentID, content: $0) }))
        }
        
        dataSource.apply(snapshot, animatingDifferences: animated, completion: nil)
    }
}
