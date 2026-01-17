//
//  NoteResultsViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import UIKit

class NoteResultsViewController: BaseViewController {

    enum Section {
        case main
    }

    // MARK: - Private Properties
    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, CollectionViewItem>!
    private var notes: [ThinkersNote]

    // MARK: - Initializers
    init(notes: [ThinkersNote]) {
        self.notes = notes
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Not Implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupCollectionView()
        configureDateSource()
        updateUI(animated: false)
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = "\(notes.count) Notes"
    }

    private func setupCollectionView() {
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: createLayout())
        collectionView.delegate = self
        collectionView.backgroundColor = .systemBackground

        collectionView.register(NoteGridCollectionViewCell.self,
                                forCellWithReuseIdentifier: NoteGridCollectionViewCell.reuseIdentifier)

        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(collectionView)
    }
}

// MARK: - UICollectionViewDataSource
extension NoteResultsViewController {
    private func createLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                              heightDimension: .fractionalHeight(1.0))

        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                               heightDimension: .estimated(130.0))

        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 3)

        let spacing: CGFloat = 12.0
        group.interItemSpacing = .fixed(spacing)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = spacing
        section.contentInsets = NSDirectionalEdgeInsets(top: 20.0,
                                                        leading: 20.0,
                                                        bottom: 20.0,
                                                        trailing: 20.0)

        let layout = UICollectionViewCompositionalLayout(section: section)
        return layout
    }

    func configureDateSource() {

        dataSource = UICollectionViewDiffableDataSource<Section, CollectionViewItem>(collectionView: collectionView, cellProvider: { collectionView, indexPath, item -> UICollectionViewCell? in
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: NoteGridCollectionViewCell.reuseIdentifier, for: indexPath)
                as? NoteGridCollectionViewCell else { return nil }
            guard let note = item.content as? ThinkersNote else { return nil }
            cell.configure(withNote: note)
            return cell
        })
    }

    func updateUI(animated: Bool) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, CollectionViewItem>()

        // Content Section
        snapshot.appendSections([.main])

        let sortedNotes = notes.sorted { first, second -> Bool in
            first.lastAccessed > second.lastAccessed
        }

        let finalItems = sortedNotes.map { note -> CollectionViewItem in
            CollectionViewItem(uid: note.documentID, content: note)
        }

        snapshot.appendItems(finalItems)
        dataSource.apply(snapshot, animatingDifferences: animated, completion: nil)
    }
}

// MARK: - UICollectionViewDelegate
extension NoteResultsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let note = dataSource.itemIdentifier(for: indexPath)?.content as? ThinkersNote {
            let noteViewController = NoteViewController(note: note)
            show(noteViewController, sender: nil)
        }
    }
}
