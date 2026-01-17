//
//  RecentNote.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct RecentNote {
    var documentID: String
    var name: String
    var thumbnailImageName: String?
    var htmlText: String?
    var noteType: String
    var created: Date
}
