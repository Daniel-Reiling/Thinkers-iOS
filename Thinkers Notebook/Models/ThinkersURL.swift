//
//  ThinkersURL.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseDynamicLinks

/// Used for generating THINKERS urls
enum ThinkersURL {

    struct Constants {
        struct WebPortal {
            static let scheme = "https"
            static let host = "thkapp.io"
        }

        struct AnnouncementsPage {
            static let scheme = "https"
            static let host = "thkapp.io"
        }
    }

    struct SocialMetadata {
        var name: String
        var description: String?
        var imageURL: String
    }

    // MARK: - Types
    enum ThinkersURLError: Error {

        case couldNotGenerateShortLink

        var localizedDescription: String {
            switch self {
            case .couldNotGenerateShortLink: return "Could not generate short link for url."
            }
        }
    }

    // MARK: - Static Methods

    /// Returns shareable url for specified folder
    ///
    /// - Parameters:
    ///     - folderID: Firestore document id for folder
    static func sharableFolderURL(folderID: String) -> URL? {
        var components = URLComponents()
        components.scheme = Constants.WebPortal.scheme
        components.host = Constants.WebPortal.host
        components.path = "/f/\(folderID)"
        return components.url
    }

    /// Returns shareable url for specified note
    ///
    /// - Parameters:
    ///     - noteID: Firestore document id for note
    static func sharableNoteURL(noteID: String) -> URL? {
        var components = URLComponents()
        components.scheme = Constants.WebPortal.scheme
        components.host = Constants.WebPortal.host
        components.path = "/n/\(noteID)"
        return components.url
    }

    /// Returns url for viewing announcement webpage
    ///
    /// - Parameters:
    ///     - announcementID: Firestore document id for announcement
    static func announcementWebpageURL(announcementID: String) -> URL? {
        var components = URLComponents()
        components.scheme = Constants.AnnouncementsPage.scheme
        components.host = Constants.AnnouncementsPage.host
        components.path = "/announcements/\(announcementID)"
        return components.url
    }

    /// Get shortened dynamic link for note
    static func shortLinkForNote(_ note: ThinkersNote, completion: @escaping (Result<URL, Error>) -> Void) {

        // Generate base static url for note
        guard let url = sharableNoteURL(noteID: note.documentID) else {
            completion(.failure(ThinkersURLError.couldNotGenerateShortLink))
            return
        }

        // Try to get download url for thumbnail
        if let imageName = note.imageThumbnailPath {
            Server.storage.downloadURL(forImage: imageName) { urlResult in
                switch urlResult {
                case .failure(let error):
                    Logger.log(level: .error, "Could not get download url for imageName: \(error.localizedDescription)")
                    let socialMetadata = SocialMetadata(name: note.name, description: note.description, imageURL: note.noteType.metadataOGImageURL())
                    self.shortLink(fromURL: url, socialMetadata: socialMetadata, completion: completion)
                case .success(let imageURLString):
                    let socialdata = SocialMetadata(name: note.name, description: note.description, imageURL: imageURLString)
                    self.shortLink(fromURL: url, socialMetadata: socialdata, completion: completion)
                }
            }
        } else {
            let socialMetadata = SocialMetadata(name: note.name, description: note.description, imageURL: note.noteType.metadataOGImageURL())
            self.shortLink(fromURL: url, socialMetadata: socialMetadata, completion: completion)
        }
    }

    /// Get shortened dynamic link for folder
    static func shortLinkForFolder(_ folder: ThinkersFolder, completion: @escaping (Result<URL, Error>) -> Void) {
        
        guard let url = sharableFolderURL(folderID: folder.documentID) else {
            completion(.failure(ThinkersURLError.couldNotGenerateShortLink))
            return
        }

        if let imageURL = folder.backgroundImageURL {
            let socialMetadata = SocialMetadata(name: folder.name, description: folder.description, imageURL: imageURL)
            self.shortLink(fromURL: url, socialMetadata: socialMetadata, completion: completion)
        } else if let color = folder.backgroundColor {
            let socialMetadata = SocialMetadata(name: folder.name, description: folder.description, imageURL: color.metadataOGImageURL())
            shortLink(fromURL: url, socialMetadata: socialMetadata, completion: completion)
        } else {
            let socialMetadata = SocialMetadata(name: folder.name, description: folder.description, imageURL: GlobalConstants.DefaultSocialMetadataImageURLs.primaryDefault)
            shortLink(fromURL: url, socialMetadata: socialMetadata, completion: completion)
        }
    }

    /// Get url given optional social data and base url
    static private func shortLink(fromURL url: URL, socialMetadata: SocialMetadata?, completion: @escaping (Result<URL, Error>) -> Void) {

        // Create link builder
        let dyamicLinksDomainURIPrefix = "https://thinkers.link"
        let linkBuilder = DynamicLinkComponents(link: url, domainURIPrefix: dyamicLinksDomainURIPrefix)

        let options = DynamicLinkComponentsOptions()
        options.pathLength = .short
        linkBuilder?.options = options

        // Add social meta OG data if exist
        if let socialMetadata = socialMetadata {
            let data = DynamicLinkSocialMetaTagParameters()
            data.title = socialMetadata.name
            data.descriptionText = socialMetadata.description
            data.imageURL = URL(string: socialMetadata.imageURL)
            linkBuilder?.socialMetaTagParameters = data
        }

        // Generate URL
        linkBuilder?.shorten(completion: { (url, _, error) in

            if let error = error {
                completion(.failure(error))
                return
            }

            guard let url = url else {
                completion(.failure(ThinkersURLError.couldNotGenerateShortLink))
                return
            }

            completion(.success(url))
        })
    }
}
