//
//  FirebaseModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import Foundation

protocol FirebaseModel {
    var schemaVersion: Int { get }
    associatedtype ObjectType
    static func decode(fromDict dict: [String: Any], documentID: String) -> ObjectType?
    func encode() -> [String: Any]?
}
