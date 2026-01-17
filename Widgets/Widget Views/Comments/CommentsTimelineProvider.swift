//
//  CommentsTimelineProvider.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import WidgetKit
import SwiftUI
import FirebaseAuth
import FirebaseCore
import FirebaseFirestore

struct CommentsTimelineProvider: TimelineProvider {

    enum CommentsTimelineError: Error {
        case userNotAuthenticated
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

    func placeholder(in context: Context) -> CommentsEntry {
        CommentsEntry(date: Date(), comments: [])
    }

    func getSnapshot(in context: Context, completion: @escaping (CommentsEntry) -> Void) {
        let currentDate = Date()
        getCommments { result in
            switch result {
            case .failure(let error):
                print(error.localizedDescription)
                let entry = CommentsEntry(date: currentDate, comments: [])
                completion(entry)
            case .success(let comments):
                let recentComments = Array(comments.prefix(10))
                fillCommentsWithNote(recentComments) { filledComments in
                    let entry = CommentsEntry(date: currentDate, comments: filledComments)
                    completion(entry)
                }
            }
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CommentsEntry>) -> Void) {
        let currentDate = Date()
        getCommments { result in
            switch result {
            case .failure(let error):
                print(error.localizedDescription)
                let entry = CommentsEntry(date: currentDate, comments: [])
                let timeline = Timeline(entries: [entry], policy: .never)
                completion(timeline)
            case .success(let comments):
                let recentComments = Array(comments.prefix(10))
                fillCommentsWithNote(recentComments) { filledComments in
                    let entry = CommentsEntry(date: currentDate, comments: filledComments)
                    let timeline = Timeline(entries: [entry], policy: .never)
                    completion(timeline)
                }
            }
        }
    }

    private func getCommments(completion: @escaping (Result<[Comment], Error>) -> Void) {
        if let user = Auth.auth().currentUser {
            Firestore.firestore().collection("Comments")
                .whereField("note_user_id", isEqualTo: user.uid)
                .getDocuments { (querySnapshot, error) in

                    if let error = error {
                        print("Error getting notes for user: \(error.localizedDescription)")
                        completion(.failure(CommentsTimelineError.unknown))
                        return
                    }

                    guard let comments = WidgetFirestoreDecoder.comments(from: querySnapshot) else {
                        print("Error getting notes for user")
                        completion(.failure(CommentsTimelineError.unknown))
                        return
                    }

                    let filteredComments = comments.filter({ $0.authorUserID != user.uid })
                    let sortedComments = filteredComments.sorted(by: { $0.created > $1.created })

                    completion(.success(sortedComments))

                }
        } else {
            completion(.failure(CommentsTimelineError.userNotAuthenticated))
        }
    }

    func fillCommentsWithNote(_ comments: [Comment], completion: @escaping ([Comment]) -> Void) {

        guard !comments.isEmpty else {
            completion(comments)
            return
        }

        if let user = Auth.auth().currentUser {
            Firestore.firestore().collection("Notes")
                .whereField("user_id", isEqualTo: user.uid)
                .getDocuments { (querySnapshot, error) in

                    if let error = error {
                        print("Error getting notes for user: \(error.localizedDescription)")
                        completion(comments)
                        return
                    }

                    guard let notes = WidgetFirestoreDecoder.recentNotes(from: querySnapshot) else {
                        completion(comments)
                        return
                    }

                    var filledComments: [Comment] = []
                    for comment in comments {
                        let noteForComment = notes.first(where: { $0.documentID == comment.noteID })
                        var newComment = comment
                        newComment.recentNote = noteForComment
                        filledComments.append(newComment)
                    }

                    completion(filledComments)
                }
        } else {
            completion(comments)
        }
    }
}

struct CommentsEntry: TimelineEntry {
    let date: Date
    let comments: [Comment]
}
