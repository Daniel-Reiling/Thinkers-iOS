//
//  RecentNotesTimelineProvider.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import WidgetKit
import SwiftUI
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore

struct RecentsNotesTimelineProvider: TimelineProvider {

    enum RecentNotesTimelineError: Error {
        case unknown
    }

    init() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()

            // Set shared keychain
            do {
                try Auth.auth().useUserAccessGroup(GlobalConstants.AppConfiguration.keychainSharingGroupID)
            } catch let error {
                print("Something: \(error.localizedDescription)")
            }
        }
    }

    func placeholder(in context: Context) -> RecentNotesEntry {
        RecentNotesEntry(date: Date(), recentNotes: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (RecentNotesEntry) -> Void) {
        let currentDate = Date()
        loadRecentNotes { result in
            switch result {
            case .failure(let error):
                print("Error getting notes: \(error.localizedDescription)")
                completion(RecentNotesEntry(date: currentDate, recentNotes: []))
            case .success(let notes):
                completion(RecentNotesEntry(date: currentDate, recentNotes: notes))
            }
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RecentNotesEntry>) -> Void) {
        let currentDate = Date()
        loadRecentNotes { result in
            switch result {
            case .failure(let error):
                print("Error getting notes: \(error.localizedDescription)")
                let entry = RecentNotesEntry(date: currentDate, recentNotes: [])
                let timeline = Timeline(entries: [entry], policy: .never)
                completion(timeline)
            case .success(let notes):
                let entry = RecentNotesEntry(date: currentDate, recentNotes: notes)
                let timeline = Timeline(entries: [entry], policy: .never)
                completion(timeline)
            }
        }
    }

    private func loadRecentNotes(completion: @escaping ((Result<[RecentNote], Error>) -> Void)) {

        if let user = Auth.auth().currentUser {

            // Try and get recent notes
            Firestore.firestore().collection("Notes")
                .whereField("user_id", isEqualTo: user.uid)
                .order(by: "date_created", descending: true)
                .limit(to: 10)
                .getDocuments { (querySnapshot, error) in

                    if let error = error {
                        completion(.failure(error))
                        return
                    }

                    guard let notes = WidgetFirestoreDecoder.recentNotes(from: querySnapshot) else {
                        completion(.failure(RecentNotesTimelineError.unknown))
                        return
                    }

                    completion(.success(notes))
                }
        } else {
            completion(.failure(RecentNotesTimelineError.unknown))
        }
    }
}

struct RecentNotesEntry: TimelineEntry {
    let date: Date
    let recentNotes: [RecentNote]
}
