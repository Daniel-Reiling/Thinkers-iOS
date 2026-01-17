//
//  VisionDocumentScanner.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import Vision
import VisionKit

class VisionDocumentScanner: NSObject {

    static var shared = VisionDocumentScanner()

    // MARK: - Types
    enum DocumentCaptureError: Error {
        case unknown
        case cancelled
    }

    typealias DocumentCaptureCompletion = ((VNDocumentCameraViewController, Result<[UIImage], Error>) -> Void)

    // MARK: - Private Properties
    private var internalCompletion: ((VNDocumentCameraViewController, [UIImage]?) -> Void)?

    // MARK: - Public Methods
    func captureDocumentsFromController(_ controller: UIViewController, completion: @escaping DocumentCaptureCompletion) {
        internalCompletion = { picker, images in
            guard let images = images else {
                DispatchQueue.main.async { completion(picker, .failure(DocumentCaptureError.unknown)) }
                return
            }
            DispatchQueue.main.async { completion(picker, .success(images)) }
        }
        startCapture(controller: controller)
    }

    // MARK: - Private Methods
    private func startCapture(controller: UIViewController) {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }
        let scannerViewController = VNDocumentCameraViewController()
        scannerViewController.delegate = self
        controller.present(scannerViewController, animated: true, completion: nil)
    }
}

// MARK: - VNDocumentCameraViewControllerDelegate
extension VisionDocumentScanner: VNDocumentCameraViewControllerDelegate {

    public func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {

        guard scan.pageCount > 0 else {
            internalCompletion?(controller, nil)
            return
        }

        var images: [UIImage] = []
        for index in 0..<scan.pageCount {
            let image = scan.imageOfPage(at: index)
            images.append(image)
        }

        internalCompletion?(controller, images)
    }
}
