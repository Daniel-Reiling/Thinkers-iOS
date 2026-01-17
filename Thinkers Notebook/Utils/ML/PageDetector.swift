//
//  PageDetector.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

enum PageType: String {
    case newNotebook = "new_notebook"
    case versionOneNotebook = "v1_tn_notebook"
    case other = "other_notebook"
}

struct PageDetector {

    // MARK: - Types
    enum PageDetectionError: Error {
        case couldNotCreateBufferFromImage
        case couldNotRunPrediction
        case couldNotDeterminePageType
        case couldNotFindMLModel
    }

    // MARK: - Private Properties
    private let model: NotebookPageDetectionV4?

    // MARK: - Initializer
    init() {
        model = try? NotebookPageDetectionV4(configuration: .init())
    }

    // MARK: - Public Methods
    func detectPage(_ image: UIImage) -> PageType? {
        guard let buffer = buffer(from: image) else { return nil }
        guard let prediction = try? model?.prediction(image: buffer) else { return nil }
        guard let type = PageType(rawValue: prediction.classLabel) else { return nil }
        return type
    }

    // MARK: - Private Methods
    private func buffer(from image: UIImage) -> CVPixelBuffer? {
        
        let attributes = [kCVPixelBufferCGImageCompatibilityKey: kCFBooleanTrue, kCVPixelBufferCGBitmapContextCompatibilityKey: kCFBooleanTrue] as CFDictionary
        var pixelBuffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(kCFAllocatorDefault, Int(image.size.width), Int(image.size.height), kCVPixelFormatType_32ARGB, attributes, &pixelBuffer)
        guard status == kCVReturnSuccess else { return nil }
        CVPixelBufferLockBaseAddress(pixelBuffer!, CVPixelBufferLockFlags(rawValue: 0))
        let pixelData = CVPixelBufferGetBaseAddress(pixelBuffer!)

        let rgbColorSpace = CGColorSpaceCreateDeviceRGB()
        let context = CGContext(data: pixelData, width: Int(image.size.width), height: Int(image.size.height), bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer!), space: rgbColorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)

        context?.translateBy(x: 0, y: image.size.height)
        context?.scaleBy(x: 1.0, y: -1.0)

        UIGraphicsPushContext(context!)
        image.draw(in: CGRect(x: 0, y: 0, width: image.size.width, height: image.size.height))
        UIGraphicsPopContext()
        CVPixelBufferUnlockBaseAddress(pixelBuffer!, CVPixelBufferLockFlags(rawValue: 0))

        return pixelBuffer
    }
}
