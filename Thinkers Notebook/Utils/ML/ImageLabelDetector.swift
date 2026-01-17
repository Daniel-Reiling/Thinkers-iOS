//
//  ImageLabelDetector.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import Firebase
import UIKit

class ImageLabelDetector {

    enum Constants {
        static let onCloudConfidenceThreshold: Float = 0.75
        static let onDeviceConfidenceThreshold: Float = 0.75
        static let maxLabelsReturned: Int = 5
    }

    // MARK: - Types
    enum ImageLabelingError: Error {
        case unknown
    }

    // MARK: - Static Methods
    static func label(_ image: UIImage, completion: @escaping (Result<[String], Error>) -> Void) {

        let image = VisionImage(image: image)

        let options = VisionCloudImageLabelerOptions()
        options.confidenceThreshold = Constants.onDeviceConfidenceThreshold

        let labeler = Vision.vision().cloudImageLabeler(options: options)
        labeler.process(image) { labels, error in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let labels = labels else {
                completion(.failure(ImageLabelingError.unknown))
                return
            }

            let imageLabels = labels.prefix(Constants.maxLabelsReturned).map({ $0.text })
            completion(.success(imageLabels))
        }
    }
}
