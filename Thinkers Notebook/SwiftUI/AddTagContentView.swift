//
//  AddTagContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/14/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct AddTagContentView: View {

    @State var tag: String
    @Environment(\.presentationMode) var presentationMode

    var previousTag: String?
    var onDismiss: (() -> Void)?
    var onSelected: ((String) -> Void)?

    var doneButtonText: String {
        return (previousTag == nil) ? "Add" : "Update"
    }

    var body: some View {
        Form {
            TextField("Enter tag name", text: $tag)
        }
        .navigationBarTitle("Add Tag", displayMode: .inline)
        .navigationBarItems(trailing:
            Button(action: {
                self.onAdd()
            }, label: {
                Text(doneButtonText)
                    .fontWeight(.semibold)
            })
            .disabled(tag.isEmpty)
        )
    }

    private func onAdd() {

        if let previous = previousTag {
            Server.update.renameTag(oldTag: previous, newTag: tag)
        } else {
            Server.update.addTag(tag)
        }
        
        onSelected?(tag)

        // Dismiss the view
        if let dismiss = onDismiss {
            dismiss()
        } else {
            presentationMode.wrappedValue.dismiss()
        }
    }
}
