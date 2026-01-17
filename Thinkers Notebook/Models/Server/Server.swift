//
//  Server.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import Foundation

class Server {
    static let fetch = FirestoreFetcher(userID: UserManager.userID)
    static let update = FirestoreUpdater(userID: UserManager.userID)
    static let storage = StorageUtils(userID: UserManager.userID)

    static let mainViewModel = MainViewModel()
}
