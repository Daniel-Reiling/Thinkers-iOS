//
//  FolderDisplayable.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

protocol FolderDisplayable {
    var documentID: String { get }
    var userID: String { get set }
    var name: String { get }
    var description: String? { get set }
    var created: Date { get }
    var lastAccessed: Date { get }
    var isShared: Bool { get set }
}

extension FolderDisplayable {
    
    var isFolder: Bool {
        self as? ThinkersFolder != nil
    }
    
    var isNote: Bool {
        self as? ThinkersNote != nil
    }
}
