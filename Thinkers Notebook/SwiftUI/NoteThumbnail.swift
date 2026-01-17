//
//  NoteThumbnail.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct NoteThumbnail: View {

    @State var image: UIImage? = UIImage(named: "guide_header")

    var body: some View {
        Image(uiImage: image ?? UIImage())
            .resizable()
            .aspectRatio(contentMode: .fill)
            .background(Color.secondary)
            .cornerRadius(6.0)
    }
}
