//
//  Dictinoary+FirebaseUtils.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseFirestore
import Foundation

extension Dictionary where Key == String {
    
    enum DictError: Error {
        case unknown(String)
    }

    func string(_ key: String) throws -> String {
        guard let value = self[key] as? String else {
            throw DictError.unknown(key)
        }
        return value
    }

    func stringOptional(_ key: String) throws -> String? {
        self[key] as? String
    }

    func stringArray(_ key: String) throws -> [String] {
        guard let value = self[key] as? [String] else {
            return []
        }
        return value
    }

    func double(_ key: String) throws -> Double {
        guard let doubleValue = self[key] as? Double else { throw DictError.unknown(key) }
        return doubleValue
    }

    func int(_ key: String) throws -> Int {
        guard let intValue = self[key] as? Int else { throw DictError.unknown(key) }
        return intValue
    }

    func intOptional(_ key: String) throws -> Int? {
        guard let intValue = self[key] as? Int else { return nil }
        return intValue
    }

    func bool(_ key: String) throws -> Bool {
        guard let boolValue = self[key] as? Bool else {
            throw DictError.unknown(key)
        }
        return boolValue
    }

    func boolOptional(_ key: String) throws -> Bool? {
        guard let boolValue = self[key] as? Bool else {
            return nil
        }
        return boolValue
    }

    func dictArray(_ key: String) throws -> [[String: Any]] {
        guard let value = self[key] as? [[String: Any]] else { throw DictError.unknown(key) }
        return value
    }

    func dictArrayOptional(_ key: String) throws -> [[String: Any]]? {
        guard let value = self[key] as? [[String: Any]] else { return nil }
        return value
    }

    func subDict(_ key: String) throws -> [String: Any] {
        guard let dictValue = self[key] as? [String: Any] else { throw DictError.unknown(key) }
        return dictValue
    }

    func subDictOptional(_ key: String) throws -> [String: Any]? {
        guard let dictValue = self[key] as? [String: Any] else { return nil }
        return dictValue
    }

    func date(_ key: String) throws -> Date {
        if let dateValue = self[key] as? Timestamp {
            return dateValue.dateValue()
        } else if let dict = self[key] as? [String: Int64] {
            let seconds = dict["_seconds"] ?? 0
            let nanoseconds = dict["_nanoseconds"] ?? 0
            return Timestamp(seconds: seconds, nanoseconds: Int32(nanoseconds)).dateValue()
        } else {
            throw DictError.unknown(key)
        }
    }

    func dateOptional(_ key: String) throws -> Date? {
        guard let dateValue = self[key] as? Date else { return nil }
        return dateValue
    }

    func noteType(_ key: String) throws -> NoteType {
        guard let stringValue = self[key] as? String else { throw DictError.unknown(key) }
        guard let type = NoteType(rawValue: stringValue) else { throw DictError.unknown(key) }
        return type
    }

    func accountType(_ key: String) throws -> AccountType {
        guard let stringValue = self[key] as? String else { throw DictError.unknown(key) }
        guard let type = AccountType(rawValue: stringValue) else { throw DictError.unknown(key) }
        return type
    }

    func folderColorOptional(_ key: String) throws -> FolderColor? {
        guard let stringValue = self[key] as? String else { return nil }
        guard let color = FolderColor(rawValue: stringValue) else { return nil }
        return color
    }
}
