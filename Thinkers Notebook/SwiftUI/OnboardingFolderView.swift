//
//  OnboardingFolderView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct OnboardingFolderView: View {

    @ObservedObject var viewModel: OnboardingFolderViewModel

    var background: some View {
        Image(uiImage: viewModel.image ?? UIImage())
            .resizable()
            .aspectRatio(contentMode: .fill)
            .background(Color(viewModel.color ?? .gray))
    }

    var body: some View {

        Image("folder_overlay_color_private")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .background(background)
            .mask(Image("folder_mask").resizable().aspectRatio(contentMode: .fit))
            .drawingGroup()
    }
}
