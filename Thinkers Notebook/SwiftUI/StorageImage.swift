//
//  StorageImage.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/19/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import struct Kingfisher.LocalFileImageDataProvider
import struct Kingfisher.KFImage

struct StorageImage: View {

    var imageName: String

    var kfSource: LocalFileImageDataProvider {
        let url = FileManager.imageDirectory!.appendingPathComponent(imageName)
        return LocalFileImageDataProvider(fileURL: url)
    }

    var body: some View {
        KFImage(source: .provider(kfSource))
    }
}
