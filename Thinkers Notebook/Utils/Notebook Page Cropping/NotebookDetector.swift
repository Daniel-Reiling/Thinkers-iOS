//
//  NotebookDetector.swift
//  notebook-page-cropping
//
//  Created by Daniel Reiling on 7/13/20.
//  Copyright © 2020 THINKERS Manifesto. All rights reserved.
//

import Foundation
import UIKit

protocol NotebookDetector {

    /// Returns cropped images of the specific sections in a THINKERS Notebook page
    ///
    /// - Parameters:
    ///     - notebookPageImage: Image of the original notebook page
    ///     - completion: Closure to handle the detection result or an error
    func detectSectionsInNotebook(_ notebookPageImage: UIImage, completion: @escaping (Result<NotebookPageDetectionResult, Error>) -> Void)
}
