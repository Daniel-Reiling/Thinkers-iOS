//
//  Announcement.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct Announcement {

    var schemaVersion = 1

    var documentID: String
    var title: String
    var subtitle: String
    var body: String
    var thumbnailURL: String
    var imageURL: String
    var dateAnnounced: Date
    var isPublished: Bool

    enum FirebaseKeys {
        static let schemaVersion = "schema_version"
        static let title = "title"
        static let subtitle = "subtitle"
        static let body = "body"
        static let thumbnailURL = "thumbnail_url"
        static let imageURL = "image_url"
        static let dateAnnounced = "date_announced"
        static let isPublished = "is_published"
    }
}

extension Announcement: FirebaseModel {

    static func decode(fromDict dict: [String: Any], documentID: String) -> Announcement? {

        do {
            
            let title = try dict.string(FirebaseKeys.title)
            let subtitle = try dict.string(FirebaseKeys.subtitle)
            let body = try dict.string(FirebaseKeys.body)
            let thumbnailURL = try dict.string(FirebaseKeys.thumbnailURL)
            let imageURL = try dict.string(FirebaseKeys.imageURL)
            let dateAnnounced = try dict.date(FirebaseKeys.dateAnnounced)
            let isPublished = try dict.bool(FirebaseKeys.isPublished)

            return Announcement(documentID: documentID,
                                title: title,
                                subtitle: subtitle,
                                body: body,
                                thumbnailURL: thumbnailURL,
                                imageURL: imageURL,
                                dateAnnounced: dateAnnounced,
                                isPublished: isPublished)
        } catch { return nil }
    }

    func encode() -> [String: Any]? {[
        FirebaseKeys.schemaVersion: schemaVersion,
        FirebaseKeys.title: title,
        FirebaseKeys.subtitle: subtitle,
        FirebaseKeys.body: body,
        FirebaseKeys.thumbnailURL: thumbnailURL,
        FirebaseKeys.imageURL: imageURL,
        FirebaseKeys.dateAnnounced: dateAnnounced,
        FirebaseKeys.isPublished: isPublished
    ]}
}
