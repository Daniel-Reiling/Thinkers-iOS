//
//  GuideViewModel.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation
import FirebaseFirestore

class GuideViewModel: ObservableObject {

    // MARK: - Private Properties
    @Published var items: [GuideSection] = []

    // MARK: - Initializer
    init() {
        loadDynamicItems()
    }

    // MARK: - Private Methods
    private func loadDynamicItems() {

        Firestore.firestore().collection(FirebaseKeys.Collections.appGuide).addSnapshotListener { [weak self] (snapshot, error) in

            guard let self = self else { return }
            guard let snapshot = snapshot, error == nil else { return }

            var sections: [GuideSection] = []
            for doc in snapshot.documents {
                let dict = doc.data()

                do {
                    let imageURL = try dict.string(GuideItem.CodingKeys.imageURL.rawValue)
                    let title = try dict.string(GuideItem.CodingKeys.title.rawValue)
                    let description = try dict.string(GuideItem.CodingKeys.description.rawValue)
                    let order = try dict.int(GuideItem.CodingKeys.order.rawValue)

                    let itemsDicts = try dict.dictArray("items")
                    var items: [GuideItem] = []
                    for itemDict in itemsDicts {

                        do {
                            let imageURL = try itemDict.stringOptional(GuideItem.CodingKeys.imageURL.rawValue)
                            let gifURL = try itemDict.stringOptional(GuideItem.CodingKeys.gifURL.rawValue)
                            let title = try itemDict.string(GuideItem.CodingKeys.title.rawValue)
                            let text = try itemDict.stringArray(GuideItem.CodingKeys.text.rawValue)
                            let buttonTitle = try itemDict.stringOptional(GuideItem.CodingKeys.buttonTitle.rawValue)
                            let buttonURL = try itemDict.stringOptional(GuideItem.CodingKeys.buttonURL.rawValue)
                            let customAction = try itemDict.stringOptional(GuideItem.CodingKeys.customAction.rawValue)
                            let customActionText = try itemDict.stringOptional(GuideItem.CodingKeys.customActionText.rawValue)

                            let newItem = GuideItem(imageURL: imageURL,
                                                    gifURL: gifURL,
                                                    title: title,
                                                    text: text,
                                                    buttonTitle: buttonTitle,
                                                    buttonURL: buttonURL,
                                                    customAction: customAction,
                                                    customActionText: customActionText)
                            items.append(newItem)
                        } catch { continue}
                    }

                    let newSection = GuideSection(imageURL: imageURL, title: title, description: description, order: order, items: items)
                    sections.append(newSection)
                } catch { continue }
            }

            self.items = sections.sorted(by: { $0.order < $1.order })
        }
    }
}
