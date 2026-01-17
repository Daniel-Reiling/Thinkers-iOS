//
//  ShareableNote.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

protocol ShareableNote: BaseViewController {
    func share(_ note: ThinkersNote)
}

extension ShareableNote {

    // MARK: - Methods For Sharing
    func share(_ note: ThinkersNote) {

        let alertController = UIAlertController(title: "Share Note", message: "How would you like to share this note?", preferredStyle: .actionSheet)

        for action in actionsForNote(note: note) {
            alertController.addAction(action)
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alertController.addAction(cancelAction)

        self.present(alertController, animated: true, completion: nil)
    }

    func actionsForNote(note: ThinkersNote) -> [UIAlertAction] {
        switch note.noteType {
        case .thinkersNote, .photoNote, .documentNote, .whiteboardNote:
            return [
                UIAlertAction(title: "Share URL", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.shareNoteURL(note: note)
                },
                UIAlertAction(title: "Share Images", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.shareImages(note: note)
                },
                UIAlertAction(title: "Save to Camera Roll", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.saveImages(note: note)
                }
            ]
        case .audioNote:
            return [
                UIAlertAction(title: "Share URL", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.shareNoteURL(note: note)
                },
                UIAlertAction(title: "Share Audio File", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.shareAudio(note: note)
                }
            ]
        case .videoNote:
            return [
                UIAlertAction(title: "Share URL", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.shareNoteURL(note: note)
                },
                UIAlertAction(title: "Share Video", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.shareVideo(note: note)
                },
                UIAlertAction(title: "Save to Camera Roll", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.saveVideo(note: note)
                }
            ]
        case .textNote:
            return [
                UIAlertAction(title: "Share URL", style: .default) { [weak self] _ in
                    guard let self = self else { return }
                    self.shareNoteURL(note: note)
                }
            ]
        }
    }

    func shareNoteURL(note: ThinkersNote) {
        guard let url = note.shareableURL else { return }
        shareItems([url]) { successful in
            if successful {
                Logger.event(.sharingNoteShared)
            }
        }
    }

    func shareImages(note: ThinkersNote) {
        guard let imageNames = note.imageNames() else { return }
        ImageTools.getImages(with: imageNames) { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .failure(let error):
                Logger.log(level: .warn, "Could not share images for note: \(error.localizedDescription)")
            case .success(let images):
                self.shareItems(images)
            }
        }
    }

    func shareAudio(note: ThinkersNote) {
        guard let audioName = (note.content as? AudioNoteContent)?.audio.audio else { return }
        AudioTools.getAudioClipNamed(audioName) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let error):
                Logger.log(level: .error, "Could not get audio clip named \(audioName). \(error.localizedDescription)")
            case .success(let audioURL):
                self.shareItems([audioURL])
            }
        }
    }

    func shareVideo(note: ThinkersNote) {
        guard let videoName = (note.content as? VideoNoteContent)?.video.video else { return }
        VideoTools.getVideoClipNamed(videoName) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let error):
                Logger.log(level: .error, "Could not get video clip named \(videoName). \(error.localizedDescription)")
            case .success(let videoURL):
                self.shareItems([videoURL])
            }
        }
    }

    func saveImages(note: ThinkersNote) {
        guard let imageNames = note.imageNames() else { return }
        ImageTools.getImages(with: imageNames) { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .failure(let error):
                Logger.log(level: .warn, "Could not share images for note: \(error.localizedDescription)")
            case .success(let images):

                let group = DispatchGroup()
                var encounteredError: Error?

                let imageSaver = ImageSaver()
                imageSaver.saveCompletion = { error in
                    if let error = error {
                        encounteredError = error
                    }
                    group.leave()
                }

                for image in images {
                    group.enter()
                    imageSaver.writeToPhotoAlbum(image: image)
                }

                group.notify(queue: .main) { [weak self] in
                    guard let self = self else { return }

                    if let error = encounteredError {
                        self.showAlert("Error", message: "There was a problem saving to your photo library. \(error.localizedDescription)")
                    } else {
                        let title = images.count > 1 ? "Images Saved" : "Image Saved"
                        self.showAlert(title, message: "Your \(images.count > 1 ? "images" : "image") have been saved to your photo library successfully.")
                    }
                }
            }
        }
    }

    func saveVideo(note: ThinkersNote) {
        guard let videoName = (note.content as? VideoNoteContent)?.video.video else { return }
        VideoTools.getVideoClipNamed(videoName) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let error):
                Logger.log(level: .error, "Could not get video clip named \(videoName). \(error.localizedDescription)")
            case .success(let videoURL):
                let videoSaver = VideoSaver()
                videoSaver.save(videoFileUrl: videoURL) { [weak self] error in
                    guard let self = self else { return }
                    if let error = error {
                        self.showAlert("Error", message: "There was a problem saving to your photo library. \(error.localizedDescription)")
                    } else {
                        self.showAlert("Video Saved", message: "Your video was saved to your photo library successfully.")
                    }
                }
            }
        }
    }
}

private extension UIViewController {
    func showAlert(_ title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let okayAction = UIAlertAction(title: "Okay", style: .default, handler: nil)
        alertController.addAction(okayAction)
        present(alertController, animated: true, completion: nil)
    }
}
