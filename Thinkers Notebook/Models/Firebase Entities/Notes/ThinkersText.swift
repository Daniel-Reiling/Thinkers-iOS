//
//  ThinkersText.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersText: DictDecodable {
    let schemaVersion = 1
    var htmlText: String
}

// MARK: - Decoding
extension ThinkersText {

    static func decode(fromDict dict: [String: Any]) -> ThinkersText? {
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersText? {
        do {
            let htmlText = try dict.string(FirebaseKeys.Text.htmlText)
            return ThinkersText(htmlText: htmlText)
        } catch { return nil }
    }
}

// MARK: - Encoding
extension ThinkersText {

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Text.htmlText: htmlText
    ]}
}
