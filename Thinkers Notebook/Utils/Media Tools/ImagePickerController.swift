//
//  ImagePickerController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit
import AVFoundation

class ImagePickerController: NSObject {

    static var shared = ImagePickerController()

    enum Constants {
        static let maximumVideoLength: TimeInterval = 60 * 2 // 2 minutes
    }

    // MARK: - Types
    enum MediaCaptureType {
        case photo
        case video
    }

    enum MediaSourceType {
        case camera
        case library
    }

    enum CaptureError: Error {
        case unknown
        case cancelled
    }

    typealias ImageCaptureCompletion = (UIImagePickerController, Result<UIImage, Error>) -> Void
    typealias VideoCaptureCompletion = (UIImagePickerController, Result<NSURL, Error>) -> Void

    // MARK: - Private Properties
    private var mediaType = MediaCaptureType.photo
    private var sourceType = MediaSourceType.camera
    private var internalCompletion: ((UIImagePickerController, Result<Any?, Error>) -> Void)?

    // MARK: - Public Methods

    /// Presents UIImagePickerController to capture single image from specified source type
    func captureImageFromController(_ controller: UIViewController, fromSource source: MediaSourceType, allowsEditing: Bool = false, withCompletion completion: @escaping ImageCaptureCompletion) {

        mediaType = .photo

        internalCompletion = { (controller, result) in

            switch result {
            case .success(let content):
                guard let image = content as? UIImage else {
                    DispatchQueue.main.async { completion(controller, .failure(CaptureError.unknown)) }
                    return
                }
                DispatchQueue.main.async { completion(controller, .success(image)) }
            case .failure(let error):
                DispatchQueue.main.async { completion(controller, .failure(error)) }
            }
        }

        captureMedia(controller: controller, type: .photo, source: source, allowsEditing: allowsEditing)
    }

    /// Presents UIImagePickerController to capture single video from specified source type
    func captureVideoFromController(_ controller: UIViewController, fromSource source: MediaSourceType, withCompletion completion: @escaping VideoCaptureCompletion) {

        mediaType = .video

        internalCompletion = { (controller, result) in
            switch result {
            case .success(let content):
                guard let videoURL = content as? NSURL else {
                    DispatchQueue.main.async { completion(controller, .failure(CaptureError.unknown)) }
                    return
                }
                DispatchQueue.main.async { completion(controller, .success(videoURL)) }
            case .failure(let error):
                DispatchQueue.main.async { completion(controller, .failure(error)) }
            }
        }

        captureMedia(controller: controller, type: .video, source: source, allowsEditing: true)
    }

    /// Checks if the user has granted the application camera permission
    func checkCameraPermission(completion: @escaping (Bool) -> Void) {
        if AVCaptureDevice.authorizationStatus(for: .video) == .authorized {
            completion(true)
        } else {
            AVCaptureDevice.requestAccess(for: .video) { (granted) in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        }
    }

    // MARK: - Private Methods
    private func captureMedia(controller: UIViewController, type: MediaCaptureType, source: MediaSourceType, allowsEditing: Bool) {

        // Check for access
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }

        let pickerController = UIImagePickerController()
        pickerController.delegate = self
        pickerController.allowsEditing = allowsEditing
        pickerController.videoQuality = .typeMedium
        pickerController.videoMaximumDuration = Constants.maximumVideoLength

        // Set media type
        switch type {
        case .photo: pickerController.mediaTypes = ["public.image"]
        case .video: pickerController.mediaTypes = ["public.movie"]
        }

        // Set source type
        switch source {
        case .camera: pickerController.sourceType = .camera
        case .library: pickerController.sourceType = .photoLibrary
        }

        controller.present(pickerController, animated: true, completion: nil)
    }
}

// MARK: - UIImagePickerControllerDelegate, UINavigationControllerDelegate
extension ImagePickerController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        switch mediaType {
        case .photo:
            if let editiedImage = info[UIImagePickerController.InfoKey.editedImage] as? UIImage {
                let scaledImage = ImageTools.downsizeLargeImage(editiedImage)
                print("OriginalImage: \(editiedImage.size)")
                print("ScaledImage: \(scaledImage.size)")
                internalCompletion?(picker, .success(scaledImage))
                return
            } else if let originalImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
                let scaledImage = ImageTools.downsizeLargeImage(originalImage)
                print("OriginalImage: \(originalImage.size)")
                print("ScaledImage: \(scaledImage.size)")
                internalCompletion?(picker, .success(scaledImage))
                return
            }
            internalCompletion?(picker, .failure(CaptureError.unknown))
        case .video:
            guard let videoURL = info[UIImagePickerController.InfoKey.mediaURL] as? NSURL else {
                internalCompletion?(picker, .failure(CaptureError.unknown))
                return
            }
            internalCompletion?(picker, .success(videoURL))
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
        internalCompletion?(picker, .failure(CaptureError.cancelled))
    }
}
