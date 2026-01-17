//
//  AppGuideContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct AppGuideContentView: View {

    @ObservedObject var viewModel = AppGuideViewModel()
    @Environment(\.presentationMode) var presentationMode
    var onDismiss: (() -> Void)?

    var body: some View {
        NavigationView {
            List {

                Image("what2")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 200)
                    .cornerRadius(6.0)
                    .clipped()
                    .padding(.vertical)

                ForEach(viewModel.items, id: \.identifier) { section in
                    Text(section.title)
                }
            }
            .listStyle(PlainListStyle())
            .navigationBarTitle("App Guide", displayMode: .large)
            .navigationBarItems(trailing:
                Button("Done", action: {
                    self.onDone()
                }).foregroundColor(.orange)
            )
        }
    }

    private func onDone() {
        if let dismiss = onDismiss {
            dismiss()
        } else {
            self.presentationMode.wrappedValue.dismiss()
        }
    }
}
