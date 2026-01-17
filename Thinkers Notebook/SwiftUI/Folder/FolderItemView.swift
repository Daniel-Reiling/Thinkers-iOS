//
//  FolderItemView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import struct Kingfisher.KFImage

struct FolderItemView: View {

    @ObservedObject var folderImageViewModel: FolderImageViewModel

    enum FolderOverlay: String {
        case colorPrivate = "folder_overlay_color_private"
        case colorPublic = "folder_overlay_color_public"
        case imagePrivate = "folder_overlay_image_private"
        case imagePublic = "folder_overlay_image_public"
    }

    var folderBackground: some View {
        if let urlString = folderImageViewModel.folder?.backgroundImageURL, let url = URL(string: urlString) {
            return AnyView(KFImage(url).resizable().aspectRatio(contentMode: .fill))
        } else if let color = folderImageViewModel.folder?.backgroundColor {
            return AnyView(Color(color.uiColor()))
        } else if folderImageViewModel.folder == nil {
            return AnyView(Color.orange)
        } else {
            return AnyView(Color.gray)
        }
    }

    var overlay: String {

        guard let folder = folderImageViewModel.folder else { return FolderOverlay.colorPrivate.rawValue }

        if folder.backgroundImageURL != nil {
            return folder.isShared ? FolderOverlay.imagePublic.rawValue : FolderOverlay.imagePrivate.rawValue
        } else if folder.backgroundColor != nil {
            return folder.isShared ? FolderOverlay.colorPublic.rawValue : FolderOverlay.colorPrivate.rawValue
        } else {
            return FolderOverlay.colorPrivate.rawValue
        }
    }

    var isMainFolder: Bool {
        return folderImageViewModel.folder == nil
    }

    var body: some View {

        VStack {
            Spacer()

            HStack {
                ZStack {
                    Image(overlay)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .background(folderBackground)

                    if isMainFolder {
                        Image("bulb_logo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 60, height: 60)
                            .padding(.top, 10)
                            .foregroundColor(.black)
                            .opacity(0.5)
                    }
                }
                .mask(Image("folder_mask").resizable().aspectRatio(contentMode: .fit))
            }
        }
        .drawingGroup()
    }
}
