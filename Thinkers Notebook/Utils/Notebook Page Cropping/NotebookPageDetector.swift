//
//  ImageDetector.swift
//  notebook-page-cropping
//
//  Created by Daniel Reiling on 7/13/20.
//  Copyright © 2020 THINKERS Manifesto. All rights reserved.
//

import Foundation
import UIKit
import Vision

class NotebookPageDetector: NotebookDetector {

    enum NotebookPageDetectionError: Error {
        case unknown
    }

    /// Vision's work kept just for reference right now and will be remove it in future.
    private var vnDetectionRequest: VNDetectRectanglesRequest {
        let request = VNDetectRectanglesRequest { (request, error) in
            if let error = error as NSError? {
                print("Error in detecting - \(error)")
                return
            } else {
                guard let observations = request.results as? [VNDetectedObjectObservation]
                    else {
                        return
                }
                print("Observations are \(observations)")
                self.visualizeObservations(observations: observations)
            }
        }
        request.minimumAspectRatio = 0.1
        // request.maximumAspectRatio = 0.5
        request.minimumSize = 0.05
        request.maximumObservations = 3
        request.regionOfInterest = CGRect(x: 0, y: 0, width: 0.9, height: 0.2)
        return request
    }
    private var processImage: UIImage?
    private var processImageCompletion: ((Result<NotebookPageDetectionResult, Error>) -> Void)?
    
    // MARK: - NotebookDetector
    func detectSectionsInNotebook(_ notebookPageImage: UIImage, completion: @escaping (Result<NotebookPageDetectionResult, Error>) -> Void) {
        
        var exampleResult = NotebookPageDetectionResult(originalImage: notebookPageImage, titleImage: nil, dateImage: nil, tagsImage: nil)
        let detectedCode = detectQRCode(notebookPageImage)

        if detectedCode == "" {
            Logger.log(level: .info, "Did not detect notebook page QR code in note capture.")
        } else {
            Logger.log(level: .info, "Detected notebook page QR code \(detectedCode).")
        }

        var result: SectionCroppingResult
        if let notebookRuler = NotebookRuler(rawValue: detectedCode) {
            result = cropToBounds(image: notebookPageImage, with: notebookRuler)
        } else {
            result = cropToBounds(image: notebookPageImage)
        }

        exampleResult.pageQRCodeValue = detectedCode
        exampleResult.titleImage = result.titleImage
        exampleResult.dateImage = result.dateImage
        exampleResult.tagsImage = result.tagImage

        completion(.success(exampleResult))
    }

    func detectSectionsInNewNotebook(_ notebookPageImage: UIImage, completion: @escaping (Result<NotebookPageDetectionResult, Error>) -> Void) {
        var result = NotebookPageDetectionResult()

        let topHeight = notebookPageImage.size.height * 0.115
        let frameForTopSection = CGRect(x: 0,
                                        y: 0,
                                        width: notebookPageImage.size.width,
                                        height: topHeight)

        let croppedTitleImage = notebookPageImage.cropTest(rect: frameForTopSection)

        result.titleImage = croppedTitleImage
        completion(.success(result))
    }
    
    func visualizeObservations(observations: [VNDetectedObjectObservation]) {

        DispatchQueue.main.async {
            guard let image = self.processImage else {
                print("Failure in retriving image")
                return
            }
            let imageSize = image.size
            var imageTransform = CGAffineTransform.identity.scaledBy(x: 1, y: -1).translatedBy(x: 0, y: -imageSize.height)
            imageTransform = imageTransform.scaledBy(x: imageSize.width, y: imageSize.height)
            UIGraphicsBeginImageContextWithOptions(imageSize, true, 0)
            let graphicsContext = UIGraphicsGetCurrentContext()
            image.draw(in: CGRect(origin: .zero, size: imageSize))
            
            graphicsContext?.saveGState()
            graphicsContext?.setLineJoin(.round)
            graphicsContext?.setLineWidth(8.0)
            
            graphicsContext?.setFillColor(red: 0, green: 0, blue: 1, alpha: 0.3)
            graphicsContext?.setStrokeColor(UIColor.blue.cgColor)
            
            observations.forEach { (observation) in
                let observationBounds = observation.boundingBox.applying(imageTransform)
                print(observationBounds)
                graphicsContext?.addRect(observationBounds)
            }
            graphicsContext?.drawPath(using: CGPathDrawingMode.fillStroke)
            graphicsContext?.restoreGState()
            
            let drawnImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            self.processImageCompletion?(.success(NotebookPageDetectionResult(originalImage: image, titleImage: drawnImage, dateImage: nil, tagsImage: nil)))
        }
    }
    
    func createVisionRequest(image: UIImage) {
        guard let cgImage = image.cgImage else {
            return
        }
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, orientation: image.cgImageOrientation, options: [:])
        DispatchQueue.global(qos: .background).async {
            do {
                try requestHandler.perform([self.vnDetectionRequest])
            } catch let error as NSError {
                print("Error in performing Image request: \(error)")
            }
        }
        
    }
    
    func cropToBounds(image: UIImage, with ruler: NotebookRuler = .sixByNineDG) -> SectionCroppingResult {
        
        let cgimage = image.cgImage!
        let contextImage: UIImage = UIImage(cgImage: cgimage)
        
        let frames = ruler.constructFrame(from: contextImage.size)
        
        let titleImageRef: CGImage = cgimage.cropping(to: frames.titleFrame)!
        let dateImageRef: CGImage = cgimage.cropping(to: frames.dateFrame)!
        let tagImageRef: CGImage = cgimage.cropping(to: frames.tagFrame)!

        let titleImage: UIImage = UIImage(cgImage: titleImageRef, scale: image.scale, orientation: image.imageOrientation)
        let dateImage: UIImage = UIImage(cgImage: dateImageRef, scale: image.scale, orientation: image.imageOrientation)
        let tagImage: UIImage = UIImage(cgImage: tagImageRef, scale: image.scale, orientation: image.imageOrientation)

        return SectionCroppingResult(titleImage: titleImage, dateImage: dateImage, tagImage: tagImage)
    }
    
    private func detectQRCode(_ image: UIImage) -> String {
        if let ciImage = CIImage(image: image) {
            var options: [String: Any]
            let context = CIContext()
            options = [CIDetectorAccuracy: CIDetectorAccuracyHigh]
            let qrDetector = CIDetector(ofType: CIDetectorTypeQRCode, context: context, options: options)
            if ciImage.properties.keys.contains(kCGImagePropertyOrientation as String) {
                options[CIDetectorImageOrientation] = ciImage.properties[(kCGImagePropertyOrientation as String)] ?? 1
            } else {
                options[CIDetectorImageOrientation] = 1
            }
            if let features = qrDetector?.features(in: ciImage, options: options), !features.isEmpty {
                for feature in features {
                    guard let qrCodeFeature = feature as? CIQRCodeFeature,
                        let qrCodeString = qrCodeFeature.messageString else {
                            print("qrcode could not be parsed")
                            continue
                    }
                    return qrCodeString
                }
            }
        }
        return ""
    }
    
}

struct SectionCroppingResult {
    var titleImage: UIImage
    var dateImage: UIImage
    var tagImage: UIImage
}

extension UIImage {
    func cropTest( rect: CGRect) -> UIImage {
        var rect = rect
        rect.origin.x*=self.scale
        rect.origin.y*=self.scale
        rect.size.width*=self.scale
        rect.size.height*=self.scale

        let imageRef = self.cgImage!.cropping(to: rect)
        let image = UIImage(cgImage: imageRef!, scale: self.scale, orientation: self.imageOrientation)
        return image
    }
}
