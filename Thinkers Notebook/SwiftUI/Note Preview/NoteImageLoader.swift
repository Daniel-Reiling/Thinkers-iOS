//
//  NoteImageLoader.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/18/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import Foundation
import SwiftUI

class NoteImageLoader: ObservableObject {

    @Published var downloadedImage: UIImage?

    func load(imageName: String) {
        ImageTools.getImageWithName(imageName) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure:
                break
            case .success(let image):
                self.downloadedImage = image
            }
        }
    }
}
