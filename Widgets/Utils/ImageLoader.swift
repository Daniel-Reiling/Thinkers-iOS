//
//  ImageLoader.swift
//  WidgetsExtension
//
//  Created by Daniel Reiling on 9/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

struct ImageLoader {

    var imageDirectory: URL {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: GlobalConstants.AppConfiguration.appGroupID)!.appendingPathComponent("content", isDirectory: true).appendingPathComponent("image", isDirectory: true)
    }

    func loadImage(with name: String) -> UIImage? {
        let filePath = imageDirectory.appendingPathComponent(name)
        let image = UIImage(contentsOfFile: filePath.path)
        return image
    }
}
