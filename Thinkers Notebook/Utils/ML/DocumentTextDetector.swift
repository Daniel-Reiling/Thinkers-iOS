//
//  DocumentTextDetector.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit
import Vision

class DocumentTextDetector {

    // MARK: - Types
    enum TextDetectionError: Error {
        case unknown
    }

    // MARK: - Static Methods
    static func detectText(_ image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {

        let request = VNRecognizeTextRequest { (request, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                completion(.failure(TextDetectionError.unknown))
                return
            }

            var detectedText: String = ""
            for observation in observations {
                guard let bestCandidate = observation.topCandidates(1).first else {
                    continue
                }

                // Found candadite
                detectedText.append(contentsOf: " \(bestCandidate.string)")
            }

            if detectedText != "" {
                completion(.success(detectedText))
                return
            }

            completion(.failure(TextDetectionError.unknown))
        }

        // Configure request
        request.recognitionLevel = .accurate

        let requests = [request]

        DispatchQueue.global(qos: .userInitiated).async {

            guard let img = image.cgImage else {
                completion(.failure(TextDetectionError.unknown))
                return
            }

            let handler = VNImageRequestHandler(cgImage: img, options: [:])

            do {
                try handler.perform(requests)
            } catch let error {
                completion(.failure(error))
            }
        }
    }
}
