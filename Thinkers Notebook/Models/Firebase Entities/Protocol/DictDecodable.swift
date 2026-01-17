//
//  DictDecodable.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

protocol DictDecodable {
    var schemaVersion: Int { get }
    associatedtype ObjectType
    static func decode(fromDict dict: [String: Any]) -> ObjectType?
    func encode() -> [String: Any]?
}
