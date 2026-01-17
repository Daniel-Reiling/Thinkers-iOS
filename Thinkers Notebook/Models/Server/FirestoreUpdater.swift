//
//  FirestoreUpdater.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class FirestoreUpdater {

    // MARK: - Types
    enum UpdaterError: Error {

        case couldNotEncodeObject
        case unknown

        var localizedDescription: String {
            switch self {
            case .couldNotEncodeObject: return "Could not encode object."
            case .unknown: return "Unknown error occured during update."
            }
        }

    }

    typealias UpdateCompletion = (Error?) -> Void
    typealias ImageUploadCompletion = (Result<String, Error>) -> Void

    // MARK: - Private Proerties
    private let userID: String
    private let database = Firestore.firestore()

    // MARK: - Initializers
    init(userID: String) {
        self.userID = userID
    }
}

// MARK: - Tag Editing
extension FirestoreUpdater {

    /// Add new tag to account.
    ///
    /// - Parameters:
    ///     - tag: Name of tag to add to account
    func addTag(_ tag: String) {
        database.collection(FirebaseKeys.Collections.users).document(userID).updateData([
            FirebaseKeys.User.tags: FieldValue.arrayUnion([tag])
        ])
    }

    /// Add new tag to account.
    ///
    /// - Parameters:
    ///     - tag: Name of tag to add to account
    func addTags(_ tags: [String]) {
        database.collection(FirebaseKeys.Collections.users).document(userID).updateData([
            FirebaseKeys.User.tags: FieldValue.arrayUnion(tags)
        ])
    }

    /// Remove tag from account. This will remove this tag on all documents as well.
    ///
    /// - Parameters:
    ///     - tag: Name of tag to remove from account
    func removeTag(_ tag: String) {
        database.collection(FirebaseKeys.Collections.users).document(userID).updateData([
            FirebaseKeys.User.tags: FieldValue.arrayRemove([tag])
        ])

        removeTagFromNotes(tag)
    }

    private func removeTagFromNotes(_ tag: String) {
        let documentsRef = database.collection(FirebaseKeys.Collections.notes)
            .whereField(FirebaseKeys.Note.userID, isEqualTo: userID)
            .whereField(FirebaseKeys.Note.tags, arrayContains: tag)
        documentsRef.getDocuments { [weak self] (snapshot, error) in
            guard let self = self else { return }

            if let error = error {
                Logger.log(level: .error, error.localizedDescription)
                return
            }

            guard let documents = snapshot?.documents else { return }

            let batch = self.database.batch()

            for doc in documents {
                batch.updateData([
                    FirebaseKeys.Note.tags: FieldValue.arrayRemove([tag])
                ], forDocument: doc.reference)
            }

            batch.commit()
        }
    }

    /// Rename existing tag for account. This will rename the tag on all documents that contain this tag.
    ///
    /// - Parameters:
    ///     - tag: Name of tag to remove from account
    func renameTag(oldTag: String, newTag: String) {

        // Remove old tag from user account
        database.collection(FirebaseKeys.Collections.users).document(userID).updateData([
            FirebaseKeys.User.tags: FieldValue.arrayRemove([oldTag])
        ])

        // Add new tag to user account
        database.collection(FirebaseKeys.Collections.users).document(userID).updateData([
            FirebaseKeys.User.tags: FieldValue.arrayUnion([newTag])
        ])

        // Rename tag on all notes
        database.collection(FirebaseKeys.Collections.notes)
            .whereField(FirebaseKeys.Note.userID, isEqualTo: userID)
            .whereField(FirebaseKeys.Note.tags, arrayContains: oldTag)
            .getDocuments { [weak self] (snapshot, error) in
                guard let self = self else { return }
                guard error == nil else { return }
                guard let snapshot = snapshot else { return }

                let batchUpdate = self.database.batch()
                for doc in snapshot.documents {
                    batchUpdate.updateData([
                        FirebaseKeys.Note.tags: FieldValue.arrayRemove([oldTag])
                    ], forDocument: doc.reference)

                    batchUpdate.updateData([
                        FirebaseKeys.Note.tags: FieldValue.arrayUnion([newTag])
                    ], forDocument: doc.reference)
                }
                batchUpdate.commit()
            }
    }
}

// MARK: - Folder Editing
extension FirestoreUpdater {

    /// Creates a new folder for the user account
    ///
    /// - Parameters:
    ///     - folder: Folder data model to use when creating the new folder
    @discardableResult
    func addFolder(_ folder: ThinkersFolder) -> String? {

        guard let data = folder.encode() else { return nil }
        let reference = database.collection(FirebaseKeys.Collections.folders).addDocument(data: data)

        // Update parent's itemcount (Could include this as a cloud function)
        if let parentID = folder.parentID {
            database.collection(FirebaseKeys.Collections.folders).document(parentID).updateData(["item_count": FieldValue.increment(Int64(1))])
        }

        return reference.documentID
    }

    /// Deletes folder from user's account
    ///
    /// - Parameters:
    ///     - folder: Folder data model to remove from user's account
    func removeFolder(_ folder: ThinkersFolder) {
        removeFolder(folder.documentID, parentFolderID: folder.parentID)
    }

    /// Deletes folder from user's account
    ///
    /// - Parameters:
    ///     - folderID: Folder document ID to remove from user's account
    func removeFolder(_ folderID: String, parentFolderID: String?) {

        // Get all folders
        database.collection(FirebaseKeys.Collections.folders)
            .whereField(FirebaseKeys.Folder.userID, isEqualTo: UserManager.userID)
            .getDocuments { [weak self] (querySnapshot, error) in

                guard let self = self else { return }

                if let error = error {
                    Logger.log(level: .error, error.localizedDescription)
                    return
                }

                guard let allFolders = querySnapshot else {
                    return
                }

                // Get all notes
                self.database.collection(FirebaseKeys.Collections.notes)
                    .whereField(FirebaseKeys.Note.userID, isEqualTo: UserManager.userID)
                    .getDocuments { [weak self] (noteQuerySnapshot, error) in

                        guard let self = self else { return }

                        if let error = error {
                            Logger.log(level: .error, error.localizedDescription)
                            return
                        }

                        guard let allNotes = noteQuerySnapshot else {
                            return
                        }

                        // We have all folders and notes now
                        let batch = self.database.batch()

                        self.batchDelete(folderID: folderID, allFolders: allFolders, allNotes: allNotes, batch: batch)

                        batch.commit { error in

                            if let error = error {
                                Logger.log(level: .error, "Error in deleting folder \(folderID): \(error.localizedDescription)")
                                return
                            }

                            Logger.log(level: .debug, "Deleted folder \(folderID)")
                        }
                    }
            }
    }

    func batchDelete(folderID: String, allFolders: QuerySnapshot, allNotes: QuerySnapshot, batch: WriteBatch) {

        // Delete subNotes
        let subNotes = allNotes.documents.filter({ snapshot in
            (try? snapshot.data().stringOptional(FirebaseKeys.Note.folderID) ?? "") == folderID
        })

        for subNote in subNotes {
            batch.deleteDocument(subNote.reference)
        }

        // Delete subfolders
        let subFolders = allFolders.documents.filter({ snapshot in
            (try? snapshot.data().stringOptional(FirebaseKeys.Folder.parentID) ?? "") == folderID
        })

        for subFolder in subFolders {
            batchDelete(folderID: subFolder.documentID, allFolders: allFolders, allNotes: allNotes, batch: batch)
        }

        // Delete this folder
        if let thisFolder = allFolders.documents.first(where: { snapshot in
            snapshot.documentID == folderID
        }) {
            batch.deleteDocument(thisFolder.reference)
        }
    }

    /// Updates folder information for given folder
    ///
    /// - Parameters:
    ///     - folder: Folder data model to update
    func updateFolder(_ folder: ThinkersFolder) {
        guard let data = folder.encode() else { return }
        database.collection(FirebaseKeys.Collections.folders).document(folder.documentID).updateData(data)
    }

    /// Updates the last modified timestamp for the given folder
    ///
    /// - Parameters:
    ///     - folderID: Firestore documentID for the folder to update
    func touchFolder(_ folderID: String) {
        database.collection(FirebaseKeys.Collections.folders).document(folderID).updateData([
            FirebaseKeys.Folder.lastAccessed: Date()
        ])
    }

    func updateItemCount(forFolder folder: ThinkersFolder, itemCount: Int) {
        database.collection(FirebaseKeys.Collections.folders).document(folder.documentID).updateData([
            FirebaseKeys.Folder.itemCount: itemCount
        ])
    }

    /// Sets the isShared property on a folder to the given value
    ///
    /// - Parameters:
    ///     - folderID: Firestore documentID for the note to update
    ///     - isShared: New isShared value to apply to note
    func setFolderIsShared(folderID: String, toValue isShared: Bool) {

        // Get all folders
        database.collection(FirebaseKeys.Collections.folders)
            .whereField(FirebaseKeys.Folder.userID, isEqualTo: UserManager.userID)
            .getDocuments { [weak self] (querySnapshot, error) in

                guard let self = self else { return }

                if let error = error {
                    Logger.log(level: .error, error.localizedDescription)
                    return
                }

                guard let allFolders = querySnapshot else {
                    return
                }

                // Get all notes
                self.database.collection(FirebaseKeys.Collections.notes)
                    .whereField(FirebaseKeys.Note.userID, isEqualTo: UserManager.userID)
                    .getDocuments { [weak self] (noteQuerySnapshot, error) in

                        guard let self = self else { return }

                        if let error = error {
                            Logger.log(level: .error, error.localizedDescription)
                            return
                        }

                        guard let allNotes = noteQuerySnapshot else {
                            return
                        }

                        // We have all folders and notes now
                        let batch = self.database.batch()

                        self.batchSetShared(folderID: folderID, isShared: isShared, allFolders: allFolders, allNotes: allNotes, batch: batch)

                        batch.commit { error in

                            if let error = error {
                                Logger.log(level: .error, "Error setting shared to \(isShared) for folder \(folderID): \(error.localizedDescription)")
                                return
                            }

                            Logger.log(level: .debug, "Set shared to \(isShared) for folder \(folderID)")
                        }
                    }
            }

    }

    private func batchSetShared(folderID: String, isShared: Bool, allFolders: QuerySnapshot, allNotes: QuerySnapshot, batch: WriteBatch) {

        // Delete subNotes
        let subNotes = allNotes.documents.filter({ snapshot in
            (try? snapshot.data().stringOptional(FirebaseKeys.Note.folderID) ?? "") == folderID
        })

        for subNote in subNotes {
            batch.updateData([FirebaseKeys.Note.isShared: isShared], forDocument: subNote.reference)
        }

        // Delete subfolders
        let subFolders = allFolders.documents.filter({ snapshot in
            (try? snapshot.data().stringOptional(FirebaseKeys.Folder.parentID) ?? "") == folderID
        })

        for subFolder in subFolders {
            batchSetShared(folderID: subFolder.documentID, isShared: isShared, allFolders: allFolders, allNotes: allNotes, batch: batch)
        }

        // Delete this folder
        if let thisFolder = allFolders.documents.first(where: { snapshot in
            snapshot.documentID == folderID
        }) {
            batch.updateData([FirebaseKeys.Folder.isShared: isShared], forDocument: thisFolder.reference)
        }
    }
    
    /// Sets the isShared property on a folder to the given value
    ///
    /// - Parameters:
    ///     - folder: Firestore document for the note to update
    ///     - isShared: New isShared value to apply to note
    func setFolderIsShared(folder: ThinkersFolder, toValue isShared: Bool) {
        setFolderIsShared(folderID: folder.documentID, toValue: isShared)
    }

    /// Uploads a folder background image to Firebase Storage and returns URL
    ///
    /// - Parameters:
    ///     - image: New image for folder background
    ///     - completion: Closure to handle resulting image URL or error
    func uploadFolderBackgroundImage(_ image: UIImage, completion: @escaping ImageUploadCompletion) {
        let storageUtils = StorageUtils(userID: userID)
        storageUtils.uploadImage(image, ofType: .folderBackground, withMetadata: nil) { (result) in
            switch result {
            case .success(let imageURL):
                DispatchQueue.main.async { completion(.success(imageURL)) }
            case .failure:
                DispatchQueue.main.async { completion(.failure(UpdaterError.unknown)) }
            }
        }
    }

    func updateShortLink(folderID: String, toValue shortLink: String) {
        database.collection(FirebaseKeys.Collections.folders).document(folderID).updateData([
            FirebaseKeys.Folder.shortLink: shortLink
        ])
    }

    func move(_ folder: ThinkersFolder, toFolder: ThinkersFolder?) {

        // Decrement count for old folder
        if let oldFolderID = folder.parentID {
            database.collection(FirebaseKeys.Collections.folders).document(oldFolderID).updateData([
                FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(-1))
            ])
        }

        // Move the folder
        database.collection(FirebaseKeys.Collections.folders).document(folder.documentID).updateData([
            FirebaseKeys.Folder.parentID: toFolder?.documentID as Any
        ])

        if let toFolder = toFolder {
            // Increment count for new folder
            database.collection(FirebaseKeys.Collections.folders).document(toFolder.documentID).updateData([
                FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(1))
            ])
        }
    }

    func move(_ note: ThinkersNote, toFolder: ThinkersFolder) {

        // Decrement count for old folder
        if let oldFolderID = note.folderID {
            database.collection(FirebaseKeys.Collections.folders).document(oldFolderID).updateData([
                FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(-1))
            ])
        }

        // Move the note
        database.collection(FirebaseKeys.Collections.notes).document(note.documentID).updateData([
            FirebaseKeys.Note.folderID: toFolder.documentID
        ])

        // Increment count for new folder
        database.collection(FirebaseKeys.Collections.folders).document(toFolder.documentID).updateData([
            FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(1))
        ])
    }

    func moveItems(fromFolder: ThinkersFolder, toFolder: ThinkersFolder) {

        // Get all folders
        database.collection(FirebaseKeys.Collections.folders)
            .whereField(FirebaseKeys.Folder.userID, isEqualTo: UserManager.userID)
            .whereField(FirebaseKeys.Folder.parentID, isEqualTo: fromFolder.documentID).getDocuments { [weak self] (snapshot, error) in
                guard let self = self else { return }
                guard let snapshot = snapshot, error == nil else { return }
                let batch = self.database.batch()
                for doc in snapshot.documents {
                    batch.updateData([FirebaseKeys.Folder.parentID: toFolder.documentID], forDocument: doc.reference)
                }
                batch.commit()

                Server.update.subtractFromItemCount(forFolder: fromFolder, count: snapshot.documents.count)
                Server.update.addToItemCount(forFolder: toFolder, count: snapshot.documents.count)
        }

        // Get all notes
        database.collection(FirebaseKeys.Collections.notes)
            .whereField(FirebaseKeys.Note.userID, isEqualTo: UserManager.userID)
            .whereField(FirebaseKeys.Note.folderID, isEqualTo: fromFolder.documentID).getDocuments { [weak self] (snapshot, error) in
                guard let self = self else { return }
                guard let snapshot = snapshot, error == nil else { return }
                let batch = self.database.batch()
                for doc in snapshot.documents {
                    batch.updateData([FirebaseKeys.Note.folderID: toFolder.documentID], forDocument: doc.reference)
                }
                batch.commit()

                Server.update.subtractFromItemCount(forFolder: fromFolder, count: snapshot.documents.count)
                Server.update.addToItemCount(forFolder: toFolder, count: snapshot.documents.count)
        }
    }

    func addToItemCount(forFolder folder: ThinkersFolder, count: Int) {
        database.collection(FirebaseKeys.Collections.folders).document(folder.documentID).updateData([
            FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(count))
        ])
    }

    func subtractFromItemCount(forFolder folder: ThinkersFolder, count: Int) {
        database.collection(FirebaseKeys.Collections.folders).document(folder.documentID).updateData([
            FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(count * -1))
        ])
    }
}

// MARK: - Note Editing
extension FirestoreUpdater {

    /// Creates a new note for the user account
    ///
    /// - Parameters:
    ///     - folder: Note data model to use when creating the new note
    func addNote(_ note: ThinkersNote, usingReference reference: DocumentReference? = nil, completion: ((Result<ThinkersNote, Error>) -> Void)?) {

        guard let noteData = note.encode() else {
            completion?(.failure(UpdaterError.couldNotEncodeObject))
            return
        }

        // Use passed in document reference if possible or create one if not
        let newDocumentReference = reference ?? database.collection(FirebaseKeys.Collections.notes).document()

        // Set data for the new note
        newDocumentReference.setData(noteData) { (error) in

            if let error = error {
                completion?(.failure(error))
                return
            }

            var returnedNote = note
            returnedNote.documentID = newDocumentReference.documentID
            completion?(.success(returnedNote))
        }

        if let folderID = note.folderID {
            database.collection(FirebaseKeys.Collections.folders).document(folderID).updateData([
                FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(1))
            ])
        }
    }

    func getNewNoteReference() -> DocumentReference {
        let newNoteReference = Firestore.firestore().collection(FirebaseKeys.Collections.notes).document()
        return newNoteReference
    }

    /// Updates a note with new content of note object
    ///
    /// - Parameters:
    ///     - note: Note data model to use when creating the new note
    func updateNote(_ note: ThinkersNote) {
        guard let data = note.encode() else { return }
        database.collection(FirebaseKeys.Collections.notes).document(note.documentID).updateData(data)
    }

    /// Deletes note from user's account
    ///
    /// - Parameters:
    ///     - note: Note data model to remove from user's account
    func removeNote(_ note: ThinkersNote) {
        removeNote(note.documentID, folderID: note.folderID)
    }
    
    /// Deletes note from user's account
    ///
    /// - Parameters:
    ///     - noteID: Note id data to remove from user's account
    func removeNote(_ noteID: String, folderID: String?) {
        database.collection(FirebaseKeys.Collections.notes).document(noteID).delete()
        if let folderID = folderID {
            database.collection(FirebaseKeys.Collections.folders).document(folderID).updateData([
                FirebaseKeys.Folder.itemCount: FieldValue.increment(Int64(-1))
            ])
        }
    }

    /// Updates the last modified timestamp for the given note
    ///
    /// - Parameters:
    ///     - folderID: Firestore documentID for the note to update
    func touchNote(_ noteID: String) {
        database.collection(FirebaseKeys.Collections.notes).document(noteID).updateData([
            "date_last_accessed": Date()
        ])
    }

    func setNoteIsShared(noteID: String, toValue isShared: Bool) {
        database.collection(FirebaseKeys.Collections.notes).document(noteID).updateData([
            FirebaseKeys.Note.isShared: isShared
        ])
    }

    func updateHTMLForTextNote(noteID: String, toValue newHTML: String) {
        database.collection(FirebaseKeys.Collections.notes).document(noteID).updateData([
            "\(FirebaseKeys.Note.content).\(FirebaseKeys.TextNoteContent.text).\(FirebaseKeys.Text.htmlText)": newHTML
        ])
    }

    func updateShortLink(noteID: String, toValue shortLink: String) {
        database.collection(FirebaseKeys.Collections.notes).document(noteID).updateData([
            FirebaseKeys.Note.shortLink: shortLink
        ])
    }
}

// MARK: - Commenting
extension FirestoreUpdater {

    /// Creates a new comment
    ///
    /// - Parameters:
    ///     - comment: Comment data model to create
    @discardableResult
    func addComment(_ comment: ThinkersComment) -> String? {
        guard let commentData = comment.encode() else { return nil }
        let newCommentReference = database.collection(FirebaseKeys.Collections.comments).addDocument(data: commentData)
        return newCommentReference.documentID
    }

    /// Marks comment read property
    func markCommentRead(_ comment: ThinkersComment, toValue isRead: Bool, completion: (() -> Void)? = nil) {
        database.collection(FirebaseKeys.Collections.comments).document(comment.documentID).updateData([
            FirebaseKeys.Comment.readByUser: isRead
        ], completion: { _ in
            completion?()
        })
    }

    /// Marks all of the users comments as read
    func markAllCommentsRead() {

        database.collection(FirebaseKeys.Collections.comments)
            .whereField(FirebaseKeys.Comment.noteUserID, isEqualTo: UserManager.userID)
            .getDocuments { [weak self] (querySnapshot, error) in

                guard let self = self else { return }
                guard let documents = querySnapshot?.documents, error == nil else { return }

                let batch = self.database.batch()

                for document in documents {
                    batch.updateData([
                        FirebaseKeys.Comment.readByUser: true
                    ], forDocument: document.reference)
                }

                batch.commit()
        }
    }
}

// MARK: - User Editing
extension FirestoreUpdater {

    /// Adds user to Firebase
    func addUser(_ user: ThinkersUser, completion: @escaping UpdateCompletion) {

        guard let userData = user.encode() else {
            completion(UpdaterError.unknown)
            return
        }

        database.collection(FirebaseKeys.Collections.users).document(user.userID).setData(userData, merge: true) { (error) in
            guard error == nil else {
                completion(error!)
                return
            }
            completion(nil)
        }
    }

    /// Updates user's Firbese Cloud Messaging token
    func updateUsersFCMToken(_ userID: String, newToken: String) {
        database.collection(FirebaseKeys.Collections.users).document(userID).updateData([
            FirebaseKeys.User.pushNotificationToken: newToken
        ])
    }

    /// Updates user name in Firestore and Firebase Auth
    ///
    /// - Parameters:
    ///     - name: New name for update
    ///     - completion: Closure to handle the response of update (error == nil upon success)
    func upddateProfileName(_ name: String, completion: @escaping UpdateCompletion) {
        database.collection(FirebaseKeys.Collections.users).document(userID).updateData([FirebaseKeys.User.name: name]) { (error) in

            guard error == nil else {
                DispatchQueue.main.async { completion(error!) }
                return
            }

            let profileChangeRequest = Auth.auth().currentUser?.createProfileChangeRequest()
            profileChangeRequest?.displayName = name
            profileChangeRequest?.commitChanges(completion: { (error) in

                guard error == nil else {
                    DispatchQueue.main.async { completion(error!) }
                    return
                }

                DispatchQueue.main.async { completion(nil) }
            })
        }
    }

    /// Updates user name in Firestore and Firebase Auth
    ///
    /// - Parameters:
    ///     - newPassword: New password for user's account
    ///     - oldPassword: Old password for user's account
    ///     - completion: Closure to handle the response of update (error == nil upon success)
    func updatePassword(newPassword: String, oldPassword: String, completion: @escaping UpdateCompletion) {

        guard let user = Auth.auth().currentUser, let email = user.email else {
            DispatchQueue.main.async { completion(UpdaterError.unknown) }
            return
        }

        Auth.auth().signIn(withEmail: email, password: oldPassword) { (authResult, error) in

            if let error = error {
                DispatchQueue.main.async { completion(error) }
                return
            }

            guard let user = authResult?.user else {
                DispatchQueue.main.async { completion(UpdaterError.unknown) }
                return
            }

            user.updatePassword(to: newPassword) { (error) in
                guard error == nil else {
                    DispatchQueue.main.async { completion(UpdaterError.unknown) }
                    return
                }

                DispatchQueue.main.async { completion(nil) }
            }
        }
    }

    /// Checks if user account exist in Firestore
    ///
    /// - Parameters:
    ///     - userID: UserID to check for in Firebase
    ///     - completion: Closure to handle resulting user object or error
    func doesUserExist(userID: String, completion: @escaping (ThinkersUser?) -> Void) {

        database.collection(FirebaseKeys.Collections.users).document(userID).getDocument { snap, error in

            guard let snap = snap, error == nil else {
                completion(nil)
                return
            }

            guard let data = snap.data(), let verifiedUser = ThinkersUser.decode(fromDict: data, documentID: userID) else {
                completion(nil)
                return
            }

            completion(verifiedUser)
        }
    }

    /// Updates user profile image in Firestore and Firebase Auth
    ///
    /// - Parameters:
    ///     - image: New profile image for user
    ///     - completion: Closure to handle resulting image URL or error
    func replaceProfileImage(_ image: UIImage, completion: @escaping ImageUploadCompletion) {

        let storageUtils = StorageUtils(userID: userID)

        storageUtils.uploadImage(image, ofType: .profile, withMetadata: nil) { [weak self] (result) in
            guard let self = self else { return }

            switch result {
            case .success(let imageURL):

                let profileChangeRequest = Auth.auth().currentUser?.createProfileChangeRequest()
                profileChangeRequest?.photoURL = URL(string: imageURL)
                profileChangeRequest?.commitChanges(completion: { [weak self] (error) in
                    guard let self = self else { return }

                    guard error == nil else {
                        DispatchQueue.main.async { completion(.failure(error!)) }
                        return
                    }

                    // Change in firestore
                    self.database.collection(FirebaseKeys.Collections.users).document(self.userID).updateData([FirebaseKeys.User.imageURL: imageURL]) { (error) in
                        guard error == nil else {
                            DispatchQueue.main.async { completion(.failure(error!)) }
                            return
                        }
                        DispatchQueue.main.async { completion(.success(imageURL)) }
                    }
                })
            case .failure:
                DispatchQueue.main.async { completion(.failure(UpdaterError.unknown)) }
            }
        }
    }
}
