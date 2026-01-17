//
//  MainLayouts.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct MainLayouts {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.interfaceListMode, defaultValue: false)
        static var interfaceListMode: Bool
    }

    // MARK: - Public Methods
    func getMainLayout(sections: [MainViewController.Section]) -> UICollectionViewCompositionalLayout {

        let layout = UICollectionViewCompositionalLayout { (sectionIndex, _) in

            guard let sectionType = sections[safe: sectionIndex] else { return nil}

            switch sectionType {
            case .folders:
                return self.getCorrectFolderSectionLayout()
            case .recents:
                return self.getCorrectRecentsSectionLayout()
            case .nearby:
                return self.nearbyNotesSection(withHeaderKind: MainViewController.HeaderKind.nearby.rawValue)
            }
        }

        return layout
    }

    // MARK: - Private Methods
    private func getCorrectFolderSectionLayout() -> NSCollectionLayoutSection {
        return Constants.interfaceListMode ? folderListLayout() : folderGridLayout()
    }

    private func getCorrectRecentsSectionLayout() -> NSCollectionLayoutSection {
        return Constants.interfaceListMode ?
            secondarySectionListLayout(withHeaderKind: MainViewController.HeaderKind.recents.rawValue) :
            secondarySectionGridLayout(withHeaderKind: MainViewController.HeaderKind.recents.rawValue)
    }

    /// Layout for folder section when there are more than 6 items
    private func folderGridLayout() -> NSCollectionLayoutSection {

        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                              heightDimension: .estimated(145))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.28),
                                               heightDimension: .estimated(290))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 2)
        let spacing: CGFloat = 12
        group.interItemSpacing = .fixed(spacing)

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuousGroupLeadingBoundary
        section.interGroupSpacing = spacing
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 20, trailing: 20)

        // Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(60.0))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: MainViewController.HeaderKind.folders.rawValue, alignment: .top)
        section.boundarySupplementaryItems = [sectionHeader]

        return section
    }

    /// Layout for folder section in list mode
    private func folderListLayout() -> NSCollectionLayoutSection {

        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(60.0))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 1)

        // Section
        let section = NSCollectionLayoutSection(group: group)

        // Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(60))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: MainViewController.HeaderKind.folders.rawValue, alignment: .top)
        section.boundarySupplementaryItems = [sectionHeader]

        return section
    }

    /// Layout for notes for seconday section in list mode
    private func secondarySectionListLayout(withHeaderKind headerKind: String) -> NSCollectionLayoutSection {

        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(60.0))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 1)

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 20, trailing: 0)

        // Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(60))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: headerKind, alignment: .top)
        section.boundarySupplementaryItems = [sectionHeader]

        return section
    }

    /// Layout for recents section
    private func secondarySectionGridLayout(withHeaderKind headerKind: String) -> NSCollectionLayoutSection {

        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0),
                                              heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.28),
                                               heightDimension: .estimated(150))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuousGroupLeadingBoundary
        section.interGroupSpacing = CGFloat(12)
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 20, trailing: 20)

        // Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(60.0))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: headerKind, alignment: .top)
        section.boundarySupplementaryItems = [sectionHeader]

        return section
    }

    /// Layout for map in nearby notes section
    private func nearbyNotesSection(withHeaderKind headerKind: String) -> NSCollectionLayoutSection {

        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(200))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 1)

        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 20, trailing: 20)

        // Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(60.0))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: headerKind, alignment: .top)
        section.boundarySupplementaryItems = [sectionHeader]

        return section
    }
}
