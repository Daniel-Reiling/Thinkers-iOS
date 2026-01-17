//
//  WidgetNoteImage.swift
//  WidgetsExtension
//
//  Created by Daniel Reiling on 9/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit

struct WidgetNoteImage: View {

    let recentNote: RecentNote
    let imageLoader = ImageLoader()

    @ViewBuilder
    var thumbnail: some View {
        ZStack {
            if let imageBackground = recentNote.thumbnailImageName,
               let image = imageLoader.loadImage(with: imageBackground) {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else if let htmlText = recentNote.htmlText {
                HStack {
                    VStack(alignment: .leading) {
                        Text(htmlText.stripOutHtml() ?? "Text Note")
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.all, 10)
            } else {
                Color(UIColor(red: 0.98, green: 0.66, blue: 0.24, alpha: 1.00))
            }
        }
    }

    var body: some View {
        thumbnail
    }
}

extension String {
    func stripOutHtml() -> String? {
        do {
            guard let data = self.data(using: .unicode) else {
                return nil
            }
            let attributed = try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html], documentAttributes: nil)
            return attributed.string
        } catch {
            return nil
        }
    }
}
