//
//  NotebookPageDetectionResult.swift
//  notebook-page-cropping
//
//  Created by Daniel Reiling on 7/13/20.
//  Copyright © 2020 THINKERS Manifesto. All rights reserved.
//

import Foundation
import UIKit

struct NotebookPageDetectionResult {

    var pageQRCodeValue: String?
    var originalImage: UIImage?
    var titleImage: UIImage?
    var dateImage: UIImage?
    var tagsImage: UIImage?
    var v2tagsDetected: [String]?
}
