//
//  VisionRectangleDetector.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/8/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import Foundation
import UIKit
import Vision

class VisionRectangleDetector {
    
    // MARK: - Types
    typealias RectangleDetectHandler = (TNRectangle?) -> Void

    // MARK: - Private Properties
    private var request = [VNRequest]()
    private var detectionCompletion: ((TNRectangle?) -> Void)?
    private var inputImage: CGImage!
    private var handlingRequest = false

    // MARK: - Initializers
    init(completion: @escaping (TNRectangle?) -> Void) {
        setupVision()
        self.detectionCompletion = completion
    }

    private func setupVision() {
        let rectangleDetectionRequest = VNDetectRectanglesRequest(completionHandler: self.handleResults)
        rectangleDetectionRequest.maximumObservations = 1
        rectangleDetectionRequest.minimumConfidence = 0.5
        rectangleDetectionRequest.minimumSize = 0.4
        rectangleDetectionRequest.maximumAspectRatio = 0.9
        rectangleDetectionRequest.minimumAspectRatio = 0.1
        rectangleDetectionRequest.quadratureTolerance = 8
        self.request = [rectangleDetectionRequest]
    }

    private func handleRectangleDetection(forImage image: CIImage) {

        let requestHandler = VNImageRequestHandler(ciImage: image, orientation: .up, options: [:])
        do {
            try requestHandler.perform(self.request)
        } catch let error {
            Logger.log(level: .error, "Error in retangle detection: \(error.localizedDescription)")
        }
    }

    private lazy var handleResults: (VNRequest, Error?) -> Void = { [weak self] request, error in

        guard let self = self else { return }

        if let error = error {
            Logger.log(level: .error, "Error in rectanlgle detection handler: \(error.localizedDescription)")
            self.detectionCompletion?(nil)
        }

        guard let observations = request.results as? [VNRectangleObservation] else {
            self.detectionCompletion?(nil)
            return
        }

        guard let detectedRectangle = observations.first else {
            self.detectionCompletion?(nil)
            return
        }

        let result = TNRectangle(topLeft: detectedRectangle.topLeft,
                               topRight: detectedRectangle.topRight,
                               bottomLeft: detectedRectangle.bottomLeft,
                               bottomRight: detectedRectangle.bottomRight,
                               boundingBox: detectedRectangle.boundingBox)

        self.detectionCompletion?(result)
    }
}

// MARK: - Public Interface
extension VisionRectangleDetector {
    func getRectangle(forImage image: CIImage) {
        self.handleRectangleDetection(forImage: image)
    }
}
