//
//  MainCollectionViewDataSource.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//
import Combine
import CoreLocation
import FirebaseFirestore
import Foundation

class MainCollectionViewDataSource {

    enum Constants {
        static let nearbyMetersFilter: Double = (1609.34 * 0.1)
    }

    // MARK: - Public Properties
    var onDataUpdated: (() -> Void)?
    var onFolderUpdate: (() -> Void)?
    var onNoteUpdate: (() -> Void)?

    var limitedTimeOfferDeadline: Date?
    var freeNotebookEligible: Bool = false

    // MARK: - Private Properties
    private var folders: [ThinkersFolder] = []
    private var notes: [ThinkersNote] = [] {
        didSet {
            calculateFolderItemCounts()

            if !syncedTags {
                ensureTagsAreSyncedWithUserAccount()
                syncedTags = true
            }
        }
    }

    private var cancellables: [AnyCancellable] = []

    private var sortingType = CollectionSortType.defaultSorting
    private var ascending = true

    private var currentLocation: CLLocation?
    private var folderItemCounts: [String: Int] = [:]

    private var foldersLoaded = false
    private var notesLoaded = false
    private var syncedTags = false

    // MARK: - Public Methods
    func startUpdating() {
        loadFolders()
        loadNotes()
        checkLimitedTimeOffer()
        checkFreeNotebookEligibility()
    }

    func setSortType(_ sortType: CollectionSortType) {

        if sortType == sortingType {
            ascending.toggle()
        } else {
            ascending = true
        }

        sortingType = sortType
    }

    var sortType: CollectionSortType {
        return sortingType
    }

    var sortingAscending: Bool {
        return ascending
    }

    /// Returns folders after processing and sorting
    var mainFolders: [ThinkersFolder] {
        return sortFolders()
    }

    /// Returns notes for recents section
    var recentNotes: [ThinkersNote] {
        let filtered = notes.filter({ !$0.systemTags.contains("Example-Note")})
        let sortedNotes = filtered.sorted(by: { $0.lastAccessed > $1.lastAccessed })
        return Array(sortedNotes.prefix(6))
    }

    var nearbyNotes: [ThinkersNote] {

        guard let location = currentLocation else { return [] }

        var filteredLocationNotes = notes.filter({ note in
            if let noteLocation = note.location {
                let noteCLLocation = CLLocation(latitude: noteLocation.latitude, longitude: noteLocation.longitude)
                return location.distance(from: noteCLLocation) < Constants.nearbyMetersFilter
            }

            return false
        })

        filteredLocationNotes.sort(by: { $0.created > $1.created })

        return filteredLocationNotes
    }

    var mainFolderItemCount: Int {
        return folderItemCounts["main"] ?? 0
    }

    // MARK: - Private Methods
    private func loadFolders() {
        cancellables.append(
            Server.mainViewModel.$folders.sink(receiveValue: { [weak self] folders in
                guard let self = self else { return }
                self.folders = folders
                if Server.mainViewModel.folderAndNotesLoaded {
                    self.foldersUpdated()
                }
            })
        )
    }

    private func loadNotes() {
        cancellables.append(
            Server.mainViewModel.$notes.sink(receiveValue: { [weak self] notes in
                guard let self = self else { return }
                self.notes = notes
                if Server.mainViewModel.folderAndNotesLoaded {
                    self.foldersUpdated()
                }
            })
        )
    }

    private func checkLimitedTimeOffer() {
        SubscriptionManager.isSubscribed { [weak self] isSubscribed in
            guard let self = self else { return }
            if !isSubscribed {
                self.limitedTimeOfferDeadline = SubscriptionManager.limitedTimeOfferDeadline()
                if self.limitedTimeOfferDeadline != nil {
                    self.dataUpdated()
                }
            }
        }
    }
    
    private func checkFreeNotebookEligibility() {
        SubscriptionManager.purchaserInfo { [weak self] userInfo, isSUbscribed in

            if !isSUbscribed || userInfo?.entitlements.active["periodType"]?.periodType == .trial {
                self?.freeNotebookEligible = true
                return
            }
            
            self?.freeNotebookEligible = false
            return
        }
    }

    private func dataUpdated() {
        DispatchQueue.main.async { [weak self] in
            self?.onDataUpdated?()
        }
    }

    private func foldersUpdated() {
        DispatchQueue.main.async { [weak self] in
            self?.onFolderUpdate?()
        }
    }

    private func notesUpdated() {
        DispatchQueue.main.async { [weak self] in
            self?.onNoteUpdate?()
        }
    }

    private func calculateFolderItemCounts() {
        folderItemCounts.removeAll()

        for note in notes {
            if let folderID = note.folderID {
                if let currentCount = folderItemCounts[folderID] {
                    folderItemCounts[folderID] = currentCount + 1
                } else {
                    folderItemCounts[folderID] = 1
                }
            } else {
                if let currentCount = folderItemCounts["main"] {
                    folderItemCounts["main"] = currentCount + 1
                } else {
                    folderItemCounts["main"] = 1
                }
            }
        }
    }

    private func ensureTagsAreSyncedWithUserAccount() {
        Firestore.firestore().collection(FirebaseKeys.Collections.users).document(UserManager.userID).getDocument { (documentSnapshot, error) in
            guard error == nil, let snapshot = documentSnapshot, let data = snapshot.data() else { return }
            guard let tags = try? data.stringArray(FirebaseKeys.User.tags) else { return }
            for note in self.notes {
                for tag in note.tags {
                    if !tags.contains(tag) {
                        Server.update.addTag(tag)
                    }
                }
            }
        }
    }

    private func sortFolders() -> [ThinkersFolder] {

        let topLevelFolders = folders.filter({ $0.parentID == nil })

        let sortedFolders: [ThinkersFolder]
        switch sortingType {
        case .dateCreated: sortedFolders = topLevelFolders.sorted(by: { $0.created < $1.created })
        case .dateModified: sortedFolders = topLevelFolders.sorted(by: { $0.lastAccessed < $1.lastAccessed })
        case .name: sortedFolders = topLevelFolders.sorted(by: { $0.name < $1.name })
        default: sortedFolders = topLevelFolders
        }

        return ascending ? sortedFolders : sortedFolders.reversed()
    }
}
