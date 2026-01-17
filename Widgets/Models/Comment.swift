//
//  Comment.swift
//  WidgetsExtension
//
//  Created by Daniel Reiling on 9/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct Comment {
    var documentID: String
    var authorName: String
    var authorUserID: String?
    var text: String
    var created: Date
    var read: Bool
    var noteID: String
    var recentNote: RecentNote?
}
