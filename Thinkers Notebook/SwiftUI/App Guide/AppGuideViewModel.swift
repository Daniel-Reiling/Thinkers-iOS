//
//  AppGuideViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation
import FirebaseFirestore

class AppGuideViewModel: ObservableObject {

    // MARK: - Private Properties
    @Published var items: [GuideSection] = []

    // MARK: - Initializer
    init() {
        loadDynamicItems()
    }

    // MARK: - Public Properties
    var onDataUpdated: (() -> Void)?

    // MARK: - Private Methods
    private func updateData() {
        DispatchQueue.main.async { [weak self] in
            self?.onDataUpdated?()
        }
    }

    private func loadDynamicItems() {

        Firestore.firestore().collection(FirebaseKeys.Collections.appGuide).getDocuments { [weak self] (snapshot, error) in
            guard let self = self else { return }
            guard let snapshot = snapshot, error == nil else { return }

            var sections: [GuideSection] = []
            for doc in snapshot.documents {
                let dict = doc.data()

                do {
                    let imageURL = try dict.string(GuideItem.CodingKeys.imageURL.rawValue)
                    let title = try dict.string(GuideItem.CodingKeys.title.rawValue)
                    let description = try dict.string(GuideItem.CodingKeys.description.rawValue)

                    let itemsDicts = try dict.dictArray("items")
                    var items: [GuideItem] = []
                    for itemDict in itemsDicts {

                        do {
                            let imageURL = try itemDict.string(GuideItem.CodingKeys.imageURL.rawValue)
                            let title = try itemDict.string(GuideItem.CodingKeys.title.rawValue)
                            let text = try itemDict.stringArray(GuideItem.CodingKeys.text.rawValue)
                            let buttonTitle = try itemDict.string(GuideItem.CodingKeys.buttonTitle.rawValue)
                            let buttonURL = try itemDict.string(GuideItem.CodingKeys.buttonURL.rawValue)

                            let newItem = GuideItem(imageURL: imageURL,
                                                    title: title,
                                                    text: text,
                                                    buttonTitle: buttonTitle,
                                                    buttonURL: buttonURL)
                            items.append(newItem)
                        } catch { continue}
                    }

                    let newSection = GuideSection(imageURL: imageURL, title: title, description: description, order: 0, items: items)
                    sections.append(newSection)
                } catch { continue }

                self.items.append(contentsOf: sections)
                self.updateData()
            }
        }
    }
}
