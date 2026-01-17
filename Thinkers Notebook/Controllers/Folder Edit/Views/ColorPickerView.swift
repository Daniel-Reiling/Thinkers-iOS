//
//  ColorPickerView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ColorPickerView: UIView {

    enum Section {
        case main
    }

    enum Cell: Hashable {
        case cancel
        case color(color: FolderColor)
    }

    // MARK: - Public Methods
    var onChanged: ((FolderColor) -> Void)?
    var onSelected: ((FolderColor) -> Void)?
    var onCancel: (() -> Void)?

    var selectedColor: FolderColor? {
        didSet {
            collectionView.reloadData()
        }
    }

    // MARK: - Private Properties
    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, Cell>!
    private var colors: [Cell] = [
        .cancel,
        .color(color: .red),
        .color(color: .orange),
        .color(color: .yellow),
        .color(color: .purple),
        .color(color: .blue),
        .color(color: .teal),
        .color(color: .green),
        .color(color: .gray)
    ]

    // MARK: - Initalizers
    override init(frame: CGRect) {
        super.init(frame: frame)

        setupCollectionView()
        configureDataSource()
        setupUI()
        updateUI(animated: false)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    // MARK: - Private Methods
    private func setupCollectionView() {
        collectionView = UICollectionView(frame: self.bounds, collectionViewLayout: createLayout())
        collectionView.register(ColorPickerCollectionViewCell.self, forCellWithReuseIdentifier: ColorPickerCollectionViewCell.reuseIdentifier)
        collectionView.delegate = self
    }

    private func configureDataSource() {
        
        dataSource = UICollectionViewDiffableDataSource<Section, Cell>(collectionView: collectionView, cellProvider: { collectionView, indexPath, cellType -> UICollectionViewCell? in

            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ColorPickerCollectionViewCell.reuseIdentifier, for: indexPath)
                as? ColorPickerCollectionViewCell else { return nil }

            switch cellType {
            case .cancel:
                cell.set(isChosen: false)
                cell.setCancelButton()
            case .color(let folderColor):
                cell.backgroundColor = folderColor.uiColor()
                cell.set(isChosen: self.selectedColor == folderColor)
            }

            return cell
        })
    }

    private func setupUI() {
        backgroundColor = .clear
        collectionView.backgroundColor = .clear

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
}

extension ColorPickerView {
    private func createLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(widthDimension: .absolute(40),
                                              heightDimension: .absolute(40))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(widthDimension: .absolute(40),
                                               heightDimension: .absolute(40))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 1)

        let spacing: CGFloat = 10
        group.interItemSpacing = .fixed(spacing)

        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuous

        section.interGroupSpacing = spacing
        section.contentInsets = NSDirectionalEdgeInsets(top: spacing,
                                                        leading: spacing,
                                                        bottom: spacing,
                                                        trailing: spacing)

        return UICollectionViewCompositionalLayout(section: section)
    }

    private func updateUI(animated: Bool) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Cell>()
        snapshot.appendSections([.main])
        snapshot.appendItems(colors)
        dataSource.apply(snapshot, animatingDifferences: animated, completion: nil)
    }
}

extension ColorPickerView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let cellType = dataSource.itemIdentifier(for: indexPath) else { return }

        switch cellType {
        case .cancel:
            onCancel?()
        case .color(let color):
            selectedColor = color
            onChanged?(color)
            collectionView.reloadData()
        }
    }
}
