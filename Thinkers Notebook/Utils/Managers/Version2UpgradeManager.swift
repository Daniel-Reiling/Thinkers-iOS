//
//  Version2UpgradeManager.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import SwiftKeychainWrapper

class Version2UpgradeManager {

    // MARK: - Types
    enum UpgradeError: Error {
        case userNotLoggedIntoFirebase
        case couldNotEncodeNewUserObject
        case couldNotEncodeFolder
        case couldNotRetireveDocuments
    }

    enum KeychainKey {
        static let fcmToken = "fcm_token"
    }

    var documentCount: Float = 0
    var completedDocuments: Float = 0
    var dispatchQueueForWork = DispatchQueue(label: "com.serial.version2upgrade")

    // MARK: - Public Methods

    func upgradeOnlyAccount(completion: @escaping (Result<ThinkersUser, Error>) -> Void) {

        // Send all work to background queue
        DispatchQueue.global(qos: .userInitiated).async {

            // Look for the user id in firebase
            guard let currentUser = Auth.auth().currentUser else {
                completion(.failure(UpgradeError.userNotLoggedIntoFirebase))
                return
            }

            let name = currentUser.displayName ?? "Ima THINKER"
            let email = currentUser.email ?? ""
            let userImageURL = currentUser.photoURL
            let pushNotificaitonToken = KeychainWrapper.standard.string(forKey: KeychainKey.fcmToken)

            let newUser = ThinkersUser(userID: currentUser.uid,
                                       name: name,
                                       email: email,
                                       imageURL: userImageURL?.absoluteString,
                                       tags: [],
                                       pushNotificationToken: pushNotificaitonToken,
                                       accountType: .free,
                                       nextRenewalDate: nil,
                                       renewalFrequency: nil)

            guard let newUserData = newUser.encode() else {
                completion(.failure(UpgradeError.couldNotEncodeNewUserObject))
                return
            }

            // Overwrite the existing account with a new account type
            Firestore.firestore().collection(FirebaseKeys.Collections.users).document(currentUser.uid).setData(newUserData)

            completion(.success(newUser))
        }
    }

    func upgradeAccount(progressUpdate: @escaping (Float) -> Void, completion: @escaping (Result<ThinkersUser, Error>) -> Void) {

        // Send all work to background queue
        DispatchQueue.global(qos: .userInitiated).async {

            // Look for the user id in firebase
            guard let currentUser = Auth.auth().currentUser else {
                completion(.failure(UpgradeError.userNotLoggedIntoFirebase))
                return
            }

            let name = currentUser.displayName ?? "Ima THINKER"
            let email = currentUser.email ?? ""
            let userImageURL = currentUser.photoURL
            let pushNotificaitonToken = KeychainWrapper.standard.string(forKey: KeychainKey.fcmToken)

            let newUser = ThinkersUser(userID: currentUser.uid,
                                       name: name,
                                       email: email,
                                       imageURL: userImageURL?.absoluteString,
                                       tags: [],
                                       pushNotificationToken: pushNotificaitonToken,
                                       accountType: .free,
                                       nextRenewalDate: nil,
                                       renewalFrequency: nil)

            guard let newUserData = newUser.encode() else {
                completion(.failure(UpgradeError.couldNotEncodeNewUserObject))
                return
            }

            // Overwrite the existing account with a new account type
            Firestore.firestore().collection(FirebaseKeys.Collections.users).document(currentUser.uid).setData(newUserData)

            // Create new folder for old notes
            let folderForNotes = ThinkersFolder(documentID: "",
                                                parentID: nil,
                                                userID: currentUser.uid,
                                                name: "Version 2 Notes",
                                                description: "These are your notes from the previous version of the app.",
                                                itemCount: nil,
                                                created: Date(),
                                                lastAccessed: Date(),
                                                backgroundColor: .orange,
                                                backgroundImageURL: nil,
                                                isShared: false,
                                                shortLink: nil)

            guard let folderData = folderForNotes.encode() else {
                completion(.failure(UpgradeError.couldNotEncodeFolder))
                return
            }

            let newFolderPath = Firestore.firestore().collection(FirebaseKeys.Collections.folders).document()
            newFolderPath.setData(folderData)

            let folderID = newFolderPath.documentID

            // Go through notes and upgrade them
            Firestore.firestore().collection("Documents").whereField("userID", isEqualTo: currentUser.uid).getDocuments { [weak self] (querySnapshot, error) in

                guard let self = self else {
                    completion(.failure(UpgradeError.couldNotRetireveDocuments))
                    return
                }

                if let error = error {
                    completion(.failure(error))
                    return
                }

                guard let snapshot = querySnapshot else {
                    completion(.failure(UpgradeError.couldNotRetireveDocuments))
                    return
                }

                let dispatchGroup = DispatchGroup()

                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.documentCount = Float(snapshot.documents.count)
                }

                // Go through documents and convert them to new documents one by one
                for document in snapshot.documents {

                    dispatchGroup.enter()

                    let newNoteReference = Server.update.getNewNoteReference()

                    self.dispatchQueueForWork.async { [weak self] in

                        guard let self = self else {
                            dispatchGroup.leave()
                            return
                        }

                        self.convertOldNoteIntoNew(document: document, noteReference: newNoteReference) { (newNote, comments) in

                            guard var note = newNote else {
                                dispatchGroup.leave()
                                return
                            }

                            note.folderID = folderID
                            note.userID = currentUser.uid

                            // Upload new note
                            Server.update.addNote(note, usingReference: newNoteReference) { (result) in
                                switch result {
                                case .failure(let error):
                                    Logger.log(level: .warn, "Could not upload new note due to reason: \(error.localizedDescription)")
                                case .success:
                                    Logger.log(level: .info, "Success uploaded old note into new note!")
                                }
                            }

                            // Upload tags to user document
                            Server.update.addTags(note.tags)

                            // Upload all comments
                            let newComments = comments
                            for index in 0..<newComments.count {
                                var comment = newComments[index]
                                comment.noteUserID = currentUser.uid
                                Server.update.addComment(comment)
                            }

                            // Update progress for user
                            DispatchQueue.main.async { [weak self] in
                                guard let self = self else { return }
                                self.completedDocuments += 1
                                progressUpdate(self.completedDocuments / self.documentCount)
                            }

                            dispatchGroup.leave()
                        }
                    }
                }

                dispatchGroup.notify(queue: DispatchQueue.main) {
                    completion(.success(newUser))
                }
            }
        }
    }

    // MARK: - Private Methods
    private func convertOldNoteIntoNew(document: QueryDocumentSnapshot,
                                       noteReference: DocumentReference,
                                       completion: @escaping (ThinkersNote?, [ThinkersComment]) -> Void) {

        // Check if older schema note or newer
        let dict = document.data()

        do {

            let schemaVersion = try dict.intOptional("schemaVersion")

            if schemaVersion != nil {
                convertSchema3Document(dict: dict, documentRefernce: noteReference, completion: completion)
            } else {
                convertSchema1Document(dict: dict, documentRefernce: noteReference, completion: completion)
            }

        } catch {
            completion(nil, [])
        }
    }

    private func convertSchema1Document(dict: [String: Any],
                                        documentRefernce: DocumentReference,
                                        completion: (ThinkersNote?, [ThinkersComment]) -> Void) {
        do {

            let date = try dict.date("date")
            let tags = getTagsFrom(try dict.dictArray("tags"))
            let imageURL = try dict.string("url")
            let comments = getCommentsFromV1(try dict.dictArrayOptional("comments"), noteID: documentRefernce.documentID)

            if let url = URL(string: imageURL), let data = try? Data(contentsOf: url), let image = UIImage(data: data) {

                // Create metadata for image
                let metadata = FileMetadata(noteType: .thinkersNote,
                                            noteID: documentRefernce.documentID,
                                            index: 0,
                                            createdDate: Date(),
                                            runMachineLearning: false)

                guard let imageName = ImageTools.uploadAndCacheNewImage(image, fileMetadata: metadata) else {
                    completion(nil, [])
                    return
                }

                let scan = ThinkersScan(image: imageName, original: nil, transcriptionText: nil)
                let thinkersContent = ThinkersNoteContent(scans: [scan])

                // Create note and return
                let newNote = ThinkersNote(documentID: "",
                                           folderID: "",
                                           userID: UserManager.userID,
                                           name: "THINKERS Note captured on \(date.noteDateTimeDisplay)",
                                            description: "THINKERS Note captured on \(date.noteDateTimeDisplay)",
                                            noteType: .thinkersNote,
                                           created: date,
                                           lastAccessed: date,
                                           lastModified: date,
                                           isShared: false,
                                           shortLink: nil,
                                           tags: tags,
                                           systemTags: [],
                                           location: nil,
                                           content: thinkersContent)

                completion(newNote, comments)
                return
            }

            completion(nil, [])

        } catch { completion(nil, []) }
    }

    private func convertSchema3Document(dict: [String: Any],
                                        documentRefernce: DocumentReference,
                                        completion: (ThinkersNote?, [ThinkersComment]) -> Void) {
        do {

            let date = try dict.date("date")
            let tags = getTagsFrom(try dict.dictArray("tags"))

            let response = getIamgesFrom(try dict.dictArray("scans"), noteID: documentRefernce.documentID)
            let images = response.0
            let comments = response.1

            var scans: [ThinkersScan] = []
            for index in 0..<images.count {

                let image = images[index]

                // Create metadata for image
                let metadata = FileMetadata(noteType: .thinkersNote,
                                            noteID: documentRefernce.documentID,
                                            index: index,
                                            createdDate: Date(),
                                            runMachineLearning: false)

                if let imageName = ImageTools.uploadAndCacheNewImage(image, fileMetadata: metadata) {
                    scans.append(ThinkersScan(image: imageName, original: nil, transcriptionText: nil))
                }

            }

            if scans.count > 0 {

                let content = ThinkersNoteContent(scans: scans)

                // Create note and return
                let newNote = ThinkersNote(documentID: "",
                                           folderID: "",
                                           userID: UserManager.userID,
                                           name: "THINKERS Note captured on \(date.noteDateTimeDisplay)",
                                            description: "THINKERS Note captured on \(date.noteDateTimeDisplay)",
                                            noteType: .thinkersNote,
                                           created: date,
                                           lastAccessed: date,
                                           lastModified: date,
                                           isShared: false,
                                           shortLink: nil,
                                           tags: tags,
                                           systemTags: [],
                                           location: nil,
                                           content: content)

                completion(newNote, comments)
                return
            }

            completion(nil, [])

        } catch { completion(nil, []) }
    }

    private func getTagsFrom(_ tags: [[String: Any]]) -> [String] {

        var tagsToReturn: [String] = []

        do {
            for tag in tags {
                if let foundTag = try tag.stringOptional("tag_title") {
                    tagsToReturn.append(foundTag)
                }
            }
        } catch { return [] }

        return tagsToReturn
    }

    private func getIamgesFrom(_ scans: [[String: Any]], noteID: String) -> ([UIImage], [ThinkersComment]) {

        var images: [UIImage] = []
        var newComments: [ThinkersComment] = []
        for index in 0..<scans.count {
            let scan = scans[index]

            if let urlString = try? scan.stringOptional("url") {
                if let url = URL(string: urlString), let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    images.append(image)
                }
            }

            let commentsFound = getCommentsFromV3(try? scan.dictArrayOptional("comments"), noteID: noteID, index: index)
            newComments.append(contentsOf: commentsFound)
        }

        return (images, newComments)
    }

    private func getCommentsFromV1(_ comments: [[String: Any]]?, noteID: String) -> [ThinkersComment] {
        guard let comments = comments else { return [] }

        var newComments: [ThinkersComment] = []
        for comment in comments {
            if let newComment = getCommentFrom(comment: comment, noteID: noteID, index: 0) {
                newComments.append(newComment)
            }
        }

        return newComments
    }

    private func getCommentsFromV3(_ comments: [[String: Any]]?, noteID: String, index: Int) -> [ThinkersComment] {
        guard let comments = comments else { return [] }

        var newComments: [ThinkersComment] = []
        for comment in comments {
            if let newComment = getCommentFrom(comment: comment, noteID: noteID, index: index) {
                newComments.append(newComment)
            }
        }

        return newComments
    }

    private func getCommentFrom(comment: [String: Any], noteID: String, index: Int) -> ThinkersComment? {
        do {

            let text = try comment.string("comment")
            let created = try comment.date("created")
            let authorName = try comment.string("name")
            let xPoint = try comment.double("x")
            let yPoint = try comment.double("y")
            let index = index

            let newComment = ThinkersComment(documentID: "",
                                             text: text,
                                             noteID: noteID,
                                             noteUserID: "",
                                             created: created,
                                             authorName: authorName,
                                             authorImageURL: nil,
                                             authorUserID: nil,
                                             parentCommentID: nil,
                                             deleted: nil,
                                             readByUser: true,
                                             imageAnnotation: CommentImageAnnoation(imageIndex: index,
                                                                                    xPosition: xPoint,
                                                                                    yPosition: yPoint))

            return newComment

        } catch { return nil  }
    }
}
