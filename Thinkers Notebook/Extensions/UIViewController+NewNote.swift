//
//  UIViewController+NewNote.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/11/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseAnalytics
import Foundation
import UIKit
import VisionKit
import Kingfisher
import SwiftKeychainWrapper
import SwiftUI
import WidgetKit

extension UIViewController {

    /// Starts capture process for new note
    ///
    /// - Parameters:
    ///     - type: NoteType to capture
    ///     - folder: Firestore document ID of folder to add note to
    func captureNewNote(ofType type: NoteType, withParentFolder parentFolder: ThinkersFolder? = nil) {

        // Check if build is should ignore subscription blocks
        guard GlobalConstants.AppConfiguration.buildType != .subscriptionIgnoring else {
            self.handleCapture(ofType: type, parentFolder: parentFolder)
            return
        }

        // THINKERS Notes are always free
        guard type != .thinkersNote else {
            self.handleCapture(ofType: type, parentFolder: parentFolder)
            return
        }

        // Check it the user is subscribed
        SubscriptionManager.isSubscribed { [weak self] isSub in
            guard let self = self else { return }
            if isSub {
                self.handleCapture(ofType: type, parentFolder: parentFolder)
            } else {

                // Check capture count
                let captureCount = KeychainWrapper.standard.integer(forKey: GlobalConstants.Keychain.noteCaptureCount) ?? 0
                if captureCount < GlobalConstants.AppConfiguration.freeCaptureLimit {
                    self.handleCapture(ofType: type, parentFolder: parentFolder)
                } else {
                    // Over limit
//                    // Display pay wall
//                    let subscribeViewController = SubscribeViewController(bannerMessaging: .hitFreeNoteLimit).withTransparentNavigationBar
//                    subscribeViewController.modalPresentationStyle = .fullScreen
//                    self.present(subscribeViewController, animated: true, completion: nil)
                    let paywall = PaywallContentView(firstLaunch: true, onDismiss: { [weak self] in
                        self?.presentedViewController?.dismiss(animated: true, completion: nil)
                    })
                    let paywallViewController = UIHostingController(rootView: paywall)
                    paywallViewController.modalPresentationStyle = .fullScreen
                    self.present(paywallViewController, animated: true, completion: nil)
                }
            }
        }
    }

    private func handleCapture(ofType type: NoteType, parentFolder: ThinkersFolder?) {

        switch type {
        case .thinkersNote:

            let scannerViewController = TNScannerViewController()
            scannerViewController.modalPresentationStyle = .fullScreen
            scannerViewController.onCompletion = { [weak self] result in
                
                guard let self = self else { return }

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")

                    DispatchQueue.main.async {
                        Spinner.shared.hide()
                        scannerViewController.dismiss(animated: true, completion: nil)
                    }

                case .success(let scanResult):

                    // Display spinner while creating note
                    Spinner.shared.show()

                    // Create new note
                    NoteCreator().newThinkersNote(fromImages: scanResult.images, parentFolder: parentFolder) { (noteResult) in
                        switch noteResult {
                        case .failure(let error):
                            Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")
                            Spinner.shared.hide()
                            scannerViewController.dismiss(animated: true, completion: nil)

                        case .success(let note):

                            DispatchQueue.main.async { [weak self] in
                                guard let self = self else { return }
                                Spinner.shared.hide()
                                self.displayNewNote(note: note, animated: false)
                                scannerViewController.dismiss(animated: true, completion: nil)
                            }

                        }
                    }
                }
            }

            present(scannerViewController, animated: true, completion: nil)

        case .documentNote:
            VisionDocumentScanner.shared.captureDocumentsFromController(self) { [weak self] (controller, result) in

                Spinner.shared.show()

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")

                    DispatchQueue.main.async {
                        Spinner.shared.hide()
                        controller.dismiss(animated: true, completion: nil)
                    }

                case .success(let images):
                    NoteCreator().newDocumentNote(fromImages: images, parentFolder: parentFolder) { (noteResult) in

                        switch noteResult {
                        case .failure(let error):

                            Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")
                            Spinner.shared.hide()
                            controller.dismiss(animated: true, completion: nil)

                        case .success(let note):

                            DispatchQueue.main.async { [weak self] in
                                guard let self = self else { return }
                                Spinner.shared.hide()
                                self.displayNewNote(note: note, animated: false)
                                controller.dismiss(animated: true, completion: nil)
                            }

                        }
                    }
                }
            }
        case .photoNote:
            ImagePickerController.shared.captureImageFromController(self, fromSource: .camera) { [weak self] (controller, result) in

                Spinner.shared.show()

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")

                    DispatchQueue.main.async {
                        Spinner.shared.hide()
                        controller.dismiss(animated: true, completion: nil)
                    }

                case .success(let image):
                    NoteCreator().newPhotoNote(fromImages: [image], parentFolder: parentFolder) { (noteResult) in

                        switch noteResult {
                        case .failure(let error):

                            Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")
                            Spinner.shared.hide()
                            controller.dismiss(animated: true, completion: nil)

                        case .success(let note):

                            DispatchQueue.main.async { [weak self] in
                                guard let self = self else { return }
                                Spinner.shared.hide()
                                self.displayNewNote(note: note, animated: false)
                                controller.dismiss(animated: true, completion: nil)
                            }

                        }
                    }
                }

            }
        case .textNote:

            Spinner.shared.show()

            NoteCreator().newTextNote(parentFolder: parentFolder) { (result) in
                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")

                    DispatchQueue.main.async {
                        Spinner.shared.hide()
                    }
                case .success(let note):
                    DispatchQueue.main.async { [weak self] in
                        guard let self = self else { return }
                        Spinner.shared.hide()
                        self.displayNewNote(note: note, animated: true)
                    }
                }
            }

        case .whiteboardNote:
            ImagePickerController.shared.captureImageFromController(self, fromSource: .camera) { [weak self] (controller, result) in

                Spinner.shared.show()

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")

                    DispatchQueue.main.async {
                        Spinner.shared.hide()
                        controller.dismiss(animated: true, completion: nil)
                    }

                case .success(let image):
                    NoteCreator().newWhiteboardNote(fromImages: [image], parentFolder: parentFolder) { (noteResult) in

                        switch noteResult {
                        case .failure(let error):

                            Logger.log(level: .warn, "Could note create new note due to reason: \(error.localizedDescription)")
                            Spinner.shared.hide()
                            controller.dismiss(animated: true, completion: nil)

                        case .success(let note):

                            DispatchQueue.main.async { [weak self] in
                                guard let self = self else { return }
                                Spinner.shared.hide()
                                self.displayNewNote(note: note, animated: false)
                                controller.dismiss(animated: true, completion: nil)
                            }

                        }
                    }
                }
            }

        case .videoNote:

            ImagePickerController.shared.captureVideoFromController(self, fromSource: .camera) { (controller, result) in

                Spinner.shared.show()

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could not create new note due to reason: \(error.localizedDescription)")
                    Spinner.shared.hide()
                    DispatchQueue.main.async {
                        controller.dismiss(animated: true, completion: nil)
                    }
                case .success(let url):
                    NoteCreator().newVideoNote(newVideoURL: url as URL, parentFolder: parentFolder, completion: { [weak self] (result) in
                        guard let self = self else { return }
                        switch result {
                        case .failure(let error):
                            Spinner.shared.hide()
                            print(error.localizedDescription)
                            controller.dismiss(animated: true, completion: nil)
                        case .success(let videoNote):
                            DispatchQueue.main.async { [weak self] in
                                guard let self = self else { return }
                                Spinner.shared.hide()
                                self.displayNewNote(note: videoNote, animated: false)
                                controller.dismiss(animated: true, completion: nil)
                            }
                        }
                    })
                }
            }
        case .audioNote:
            AudioCaptureViewController().captureAudioFromController(self) { [weak self] result in

                Spinner.shared.show()

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could not create new note due to reason: \(error.localizedDescription)")
                    Spinner.shared.hide()
                case .success(let params):

                    let urlString = params.0.absoluteString

                    NoteCreator().newAudioNote(fromFileURL: urlString, parentFolder: parentFolder) { (audioResult) in
                        switch audioResult {
                        case .failure(let error):
                            Logger.log(level: .warn, "Could not create new note due to reason: \(error.localizedDescription)")
                            Spinner.shared.hide()
                        case .success(let audioNote):
                            DispatchQueue.main.async { [weak self] in
                                guard let self = self else { return }
                                Spinner.shared.hide()
                                self.displayNewNote(note: audioNote, animated: false)
                            }
                        }
                    }
                }
            }
        }
    }

    /// Show capture menu
    ///
    /// - Parameters:
    ///     - folder: Firestore document ID of folder to add note to
    func captureMenu(with parentFolder: ThinkersFolder) {
        guard let tabbar = tabBarController as? MainTabBarController else { return }
        tabbar.toggleCaptureMenu()
    }

    // MARK: - Private Methods
    private func displayNewNote(note: ThinkersNote, animated: Bool) {

        // Log note capture for Firebase Analytics
        Analytics.logEvent(FirebaseKeys.Event.noteCaptured, parameters: [
            FirebaseKeys.EventParameter.noteType: note.noteType.rawValue
        ])

        // Reload widget displaying recent notes
        if #available(iOS 14.0, *) {
            WidgetCenter.shared.reloadTimelines(ofKind: GlobalConstants.WidgetKind.recentNotesWidget)
        }

        // Increment the capture count for notes
        let count = KeychainWrapper.standard.integer(forKey: GlobalConstants.Keychain.noteCaptureCount) ?? 0
        let newCount = count + 1
        KeychainWrapper.standard.set(newCount, forKey: GlobalConstants.Keychain.noteCaptureCount)
        Logger.log(level: .info, "Note capture count: \(newCount)")

        if newCount == 1 {
            Logger.event(.firstNoteCreated)
        } else {
            Logger.event(.noteCreated, parameters: ["note_type": note.noteType.rawValue])
        }

        // Procced to the note screen
        let noteViewController = NoteViewController(note: note)
        if let selTabbarController = self as? MainTabBarController {
            if let navController = selTabbarController.selectedViewController as? UINavigationController {
                navController.pushViewController(noteViewController, animated: animated)
            }
        } else if let navController = navigationController {
            navController.pushViewController(noteViewController, animated: animated)
        }
    }
}
