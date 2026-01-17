//
//  CollectionSortType.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

enum CollectionSortType: String, CaseIterable {

    case dateModified = "Date Modified"
    case dateCreated = "Date Created"
    case tags = "Tags"
    case type = "Type"
    case comments = "Comments"
    case name = "Name"

    /// Returns the default sorting method that should be used within list
    static var defaultSorting: CollectionSortType {
        return CollectionSortType.dateCreated
    }

    /// Returns sorting types that can be used on a list of folders (e.g. Home screen)
    static func sortingTypesForFolders() -> [CollectionSortType] {
        return [
            .dateModified,
            .dateCreated,
            .name
        ]
    }

    /// Returns sorting types that can be used on a list of folders and notes combined (e.g. Folder screen)
    static func sortingTypesForFoldersAndNotes() -> [CollectionSortType] {
        return [
            .dateModified,
            .dateCreated,
            .name
        ]
    }
}
