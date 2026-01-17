//
//  FileManager+Utils.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension FileManager {

    static var sharedAppGroupDirectory: URL {
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: GlobalConstants.AppConfiguration.appGroupID)!
    }

    static var imageDirectory: URL? {
        urlForFolder("image")
    }

    static var videoDirectory: URL? {
        urlForFolder("video")
    }

    static var audioDirectory: URL? {
        urlForFolder("audio")
    }

    static func urlForFolder(_ folderName: String) -> URL? {
        let folderPath = sharedAppGroupDirectory.appendingPathComponent("content").appendingPathComponent(folderName, isDirectory: true)

        if !FileManager.default.fileExists(atPath: folderPath.path) {
            do {
                try FileManager.default.createDirectory(at: folderPath, withIntermediateDirectories: true, attributes: nil)
            } catch { return nil }
        }

        return folderPath
    }
}
