//
//  ThinkersLocation.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct ThinkersLocation {

    let schemaVersion = 1

    var name: String?
    var latitude: Double
    var longitude: Double

    /// Name or coordinates used to represent the location in UI
    var title: String {
        return name ?? String(format: "%.4f, %.4f", latitude, longitude)
    }
}

extension ThinkersLocation: DictDecodable {

    static func decode(fromDict dict: [String: Any]) -> ThinkersLocation? {

        // If schemaVersion does not exist attempt to decode for first schema version
        guard let schemaVersion = dict[FirebaseKeys.schemaVersion] as? Int else { return nil }

        // Decode note based on which schema version is present
        switch schemaVersion {
        case 1: return decodeSchemaVersion1(dict)
        default: return nil
        }
    }

    private static func decodeSchemaVersion1(_ dict: [String: Any]) -> ThinkersLocation? {
        do {
            let name = try dict.stringOptional(FirebaseKeys.Location.name)
            let lat = try dict.double(FirebaseKeys.Location.latitude)
            let lon = try dict.double(FirebaseKeys.Location.longitude)
            return ThinkersLocation(name: name, latitude: lat, longitude: lon)
        } catch { return nil }
    }

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.Location.name: name as Any,
        FirebaseKeys.Location.latitude: latitude,
        FirebaseKeys.Location.longitude: longitude
    ]}
}
