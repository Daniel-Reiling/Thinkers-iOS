//
//  SearchLayout.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 15/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct SearchLayout {
    
    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.interfaceListMode, defaultValue: false)
        static var interfaceListMode: Bool
    }
    
    // MARK: - Public Methods
    func getLayout() -> UICollectionViewCompositionalLayout {
        let layout = UICollectionViewCompositionalLayout { (sectionIndex, _) in
            
            guard let sectionType = SearchResultsController.Section(rawValue: sectionIndex) else { return nil }
            switch sectionType {
            case .folders:
                return self.getCorrectFolderSectionLayout()
            case .notes:
                return self.getCorrectRecentsSectionLayout()
            }
        }
        return layout
    }
    
    // MARK: - Private Methods
    private func getCorrectFolderSectionLayout() -> NSCollectionLayoutSection {
        if Constants.interfaceListMode {
            return folderListLayout()
        } else {
            return folderGridLayout()
        }
    }
    
    private func getCorrectRecentsSectionLayout() -> NSCollectionLayoutSection {
        if Constants.interfaceListMode {
            return recentListLayout()
        } else {
            return recentGridLayout()
        }
    }
    
    /// Layout for folder section when there are more than 6 items
    private func folderGridLayout() -> NSCollectionLayoutSection {
        
        // Item
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        
        // Group
        let groupSize = NSCollectionLayoutSize(widthDimension: .absolute(120), heightDimension: .absolute(288))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 2)
        let spacing: CGFloat = 12.0
        group.interItemSpacing = .fixed(spacing)
        
        // Section
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuousGroupLeadingBoundary
        section.interGroupSpacing = spacing
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 20, trailing: 20)
        
        // Header
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(60.0))
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: SearchResultsController.HeaderKind.folders.rawValue, alignment: .top)
        section.boundarySupplementaryItems = [sectionHeader]
        
        return section
    }
    
    /// Layout for recents section
    private func recentGridLayout() -> NSCollectionLayoutSection {
        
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
    
    /// Layout for notes recents section in list mode
    private func recentListLayout() -> NSCollectionLayoutSection {
        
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
        let sectionHeader = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: headerSize, elementKind: SearchResultsController.HeaderKind.notes.rawValue, alignment: .top)
        section.boundarySupplementaryItems = [sectionHeader]
        
        return section
    }
    
}
