//
//  BaseImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/17/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher
import FirebaseStorage

class BaseKingfisherImageView: UIImageView {

    // MARK: - Types
    enum TransitionType {

        /// Fades image in when loaded
        case fade

        // Applies no transition when image is loaded
        case none
    }

    enum ImageDownsamplingOption: Double {

        /// Downsamples image to 50 * 50
        case small

        /// Downsamples image to 200 x 200
        case medium

        /// Downsamples image to 1000 x 1000
        case large

        /// Applys no downsampling to image
        case none
    }

    // MARK: - Private Properties
    private var downloadTask: DownloadTask?

    // MARK: - Public Methods

    /// Set image using Firebase Storage file name
    func setImage(withStorageName name: String?,
                  downsampling: ImageDownsamplingOption = .none,
                  transition: TransitionType = .none,
                  completion: ((Bool) -> Void)? = nil) {

        cancelAndReset()

        let scaleFactor = UIScreen.main.bounds

        // Generate image local file URL
        guard let name = name else { return }
        guard let fileURL = FileManager.imageDirectory?.appendingPathComponent(name) else { return }

        // Check if file is already in local storage
        if FileManager.default.fileExists(atPath: fileURL.path) {
            setImageFromFileUsingKingfisher(fileURL: fileURL,
                                            downsampling: downsampling,
                                            transition: transition,
                                            scaleFactor: scaleFactor,
                                            completion: completion)
        } else {

            // File is not in local storage, download file from Firebase Storage and write to file, then continue
            let storageReferencePath = "\(FirebaseKeys.Storage.userContent)/\(UserManager.userID)/\(FirebaseKeys.Storage.image)/\(name)"
            Storage.storage().reference(withPath: storageReferencePath).write(toFile: fileURL) { [weak self] (url, error) in
                guard error == nil else {
                    Logger.log(level: .debug, "Could not download image from Firebase Storage due to reason: \(error!.localizedDescription)")
                    return
                }

                guard let url = url else {
                    Logger.log(level: .debug, "Could not download image from Firebase Storage")
                    return
                }

                self?.setImageFromFileUsingKingfisher(fileURL: url,
                                                      downsampling: downsampling,
                                                      transition: transition,
                                                      scaleFactor: scaleFactor,
                                                      completion: completion)
            }
        }
    }

    /// Cancels all download task and reset imageView to default
    func cancelAndReset() {
        downloadTask?.cancel()
        downloadTask = nil
        image = nil
    }

    // MARK: - Private Methods
    private func setImageFromFileUsingKingfisher(fileURL: URL,
                                                 downsampling: ImageDownsamplingOption,
                                                 transition: TransitionType,
                                                 scaleFactor: CGRect,
                                                 completion: ((Bool) -> Void)? = nil) {

        var downsamplingSize: CGSize?
        switch downsampling {
        case .small: downsamplingSize = CGSize(width: 50, height: 50)
        case .medium: downsamplingSize = CGSize(width: 200, height: 200)
        case .large: downsamplingSize = CGSize(width: 1000, height: 1000)
        case .none: break
        }

        var options: [KingfisherOptionsInfoItem] = []

        if let size = downsamplingSize {
            options.append(.processor(DownsamplingImageProcessor(size: size)))
            options.append(.scaleFactor(UIScreen.main.scale))
        }

        switch transition {
        case .fade: options.append(.transition(ImageTransition.fade(0.3)))
        default: break
        }

        let localImageDataProvider = LocalFileImageDataProvider(fileURL: fileURL)

        self.downloadTask = kf.setImage(with: localImageDataProvider, placeholder: nil, options: options, progressBlock: nil, completionHandler: { result in
            DispatchQueue.main.async {
                switch result {
                case .failure:
                    completion?(false)
                case .success:
                    completion?(true)
                }
            }
        })
    }

}
