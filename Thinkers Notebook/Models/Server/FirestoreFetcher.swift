//
//  FirestoreFetcher.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/22/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseFirestore

class FirestoreFetcher {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.lastAnnouncementDismissDate, defaultValue: nil)
        static var lastAnnouncementDismissDate: Date?
    }

    // MARK: - Types
    enum FetcherError: Error {
        case invalidSnapshot
        case decodingError
        case unknown
    }
    
    typealias AnnouncementsHanlder = (Result<[Announcement], Error>) -> Void

    // MARK: - Private Proerties
    private let userID: String
    private let database = Firestore.firestore()

    // MARK: - Initializers
    init(userID: String) {
        self.userID = userID
    }

    // MARK: - Private Methods
    func fetchNewAnnouncements(handler: @escaping AnnouncementsHanlder) {

        // First time we check for announcments will set this value so that
        // all previous announcements are filtered out.
        if Constants.lastAnnouncementDismissDate == nil {
            Constants.lastAnnouncementDismissDate = Date()
        }

        guard let lastDismissalDate = Constants.lastAnnouncementDismissDate else {
            DispatchQueue.main.async { handler(.failure(FetcherError.unknown)) }
            return
        }

        fetchAnnouncements { (result) in
            switch result {
            case .success(let announcements):
                // Filter out results that are older than last dismissal date
                let newAnnouncements = announcements.filter({ $0.dateAnnounced < Date() })
                let filteredAnnouncements = newAnnouncements.filter({ $0.dateAnnounced > lastDismissalDate })
                DispatchQueue.main.async { handler(.success(filteredAnnouncements)) }
            case .failure(let error):
                DispatchQueue.main.async { handler(.failure(error)) }
            }
        }
    }

    /// Fetches all announcements from DB that are marked as published
    private func fetchAnnouncements(handler: @escaping AnnouncementsHanlder) {

    }
}
