//
//  HandwritingDetector.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/20/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import Foundation
import UIKit

class HandwritingDetector {

    // MARK: - Types
    enum HandwritingError: Error {
        case unknown

        var localizedDescription: String {
            switch  self {
            case .unknown: return "An unknown error occurred during handwriting recognition attempt."
            }
        }
    }

    // MARK: - Public Methods
    func detectText(inImage image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {

        // Create the Recognizer
        let vision = Vision.vision()
        let options = VisionCloudDocumentTextRecognizerOptions()
        options.languageHints = ["en"]
        let textRecognizer = vision.cloudDocumentTextRecognizer(options: options)

        let imageToDetect = VisionImage(image: image)

        // Start recognizing process
        textRecognizer.process(imageToDetect) { (documentText, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let text = documentText?.text else {
                completion(.failure(HandwritingError.unknown))
                return
            }

            // Recognized Text
            completion(.success(text))
        }
    }
}
