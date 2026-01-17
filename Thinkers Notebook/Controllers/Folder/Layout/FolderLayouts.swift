//
//  FolderLayouts.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/10/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct FolderLayouts {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.interfaceListMode, defaultValue: false)
        static var interfaceListMode: Bool
    }

    // MARK: - Public Methods
    func getCurrentLayout() -> UICollectionViewCompositionalLayout {
        let section = Constants.interfaceListMode ? listLayout() : gridLayout()
        return UICollectionViewCompositionalLayout(section: section)
    }

    // MARK: - Private Methods
    private func gridLayout() -> NSCollectionLayoutSection {

        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(160))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 3)

        let spacing = CGFloat(10)
        group.interItemSpacing = .fixed(spacing)

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = spacing
        section.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 10, bottom: 10, trailing: 10)

        return section
    }

    private func listLayout() -> NSCollectionLayoutSection {

        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(60.0))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 1)

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 20, trailing: 0)

        return section
    }
}
