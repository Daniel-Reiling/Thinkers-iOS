//
//  EditTextView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/18/21.
//  Copyright © 2021 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit

struct EditSection: Identifiable {
    var id = UUID()
    var index: Int
    var text: String
}

struct EditTextView: View {
    
    @Environment(\.presentationMode) var presentationMode
    
    let note: ThinkersNote
    let onDismiss: (() -> Void)
    
    @State var text: String = ""
    
    init(note: ThinkersNote, onDismiss: @escaping (() -> Void)) {
        self.note = note
        self.onDismiss = onDismiss
        
        if let transcription = (note.content as? AudioNoteContent)?.audio.transcriptionText {
            text = transcription
        }
    }
    
    var textFields: [String] {
        
        // Audio
        if let audioNoteTranscription = (note.content as? AudioNoteContent)?.audio.transcriptionText {
            return [audioNoteTranscription]
        }
        
        // Video
        if let videoNoteTranscription = (note.content as? VideoNoteContent)?.video.transcriptionText {
            return [videoNoteTranscription]
        }
        
        // Thinkers
        if let thinkersNoteTranscriptions = (note.content as? ThinkersNoteContent)?.scans.compactMap({ $0.transcriptionText }) {
            return thinkersNoteTranscriptions
        }
        
        // Document
        if let documentNoteTranscriptions = (note.content as? DocumentNoteContent)?.documents.compactMap({ $0.transcriptionText }) {
            return documentNoteTranscriptions
        }
        
        // Whiteboard
        if let whiteboardNoteTranscriptions = (note.content as? WhiteboardNoteContent)?.whiteboards.compactMap({ $0.transcriptionText }) {
            return whiteboardNoteTranscriptions
        }
        
        return []
    }
    
    var body: some View {
        NavigationView {
            EditListView(note: note, texts: textFields, onDismiss: onDismiss)
            .navigationBarTitle("Edit", displayMode: .inline)
        }
        .accentColor(Color(UIColor.primaryColor))
    }
    
    // MARK: Action Handlers
    
    private func onDone() {
        
        // Save stuffs
        
        presentationMode.wrappedValue.dismiss()
    }
    
    private func onBack() {
        presentationMode.wrappedValue.dismiss()
    }
    
    // MARK: Private Methods
    
    private func getTextsArray(from note: ThinkersNote) -> [String] {
        return []
    }
    
}

struct EditListView: View {
    
    @Environment(\.presentationMode) var presentationMode
    
    @State var note: ThinkersNote
    @State var texts: [String]
    let onDismiss: (() -> Void)
    
    var body: some View {
        List {
            ForEach(0..<texts.count, id: \.self) { index in
                Section(header: Text("Page \(index + 1)")) {
                    TextEditor(text: $texts[index])
                }
            }
        }
        .listStyle(GroupedListStyle())
        .navigationBarItems(leading:
                Button(action: onBack) {
                    Text("Cancel")
                },
            trailing:
                Button(action: onDone) {
                    Text("Save")
                }
        )
    }
    
    private func onDone() {
        
        // Save stuffs
        switch note.noteType {
        case .audioNote:
            if var audioNoteContent = (note.content as? AudioNoteContent) {
                audioNoteContent.audio.transcriptionText = texts[0]
                note.content = audioNoteContent
                Server.update.updateNote(note)
            }
        case .videoNote:
            if var videoNoteContent = (note.content as? VideoNoteContent) {
                videoNoteContent.video.transcriptionText = texts[0]
                note.content = videoNoteContent
                Server.update.updateNote(note)
            }
        case .thinkersNote:
            if var thinkersNoteContent = (note.content as? ThinkersNoteContent) {
                for (index, _) in thinkersNoteContent.scans.enumerated() {
                    guard thinkersNoteContent.scans.count > index, texts.count > index else { continue }
                    thinkersNoteContent.scans[index].transcriptionText = texts[index]
                }
                note.content = thinkersNoteContent
                Server.update.updateNote(note)
            }
        case .documentNote:
            if var documentNoteContent = (note.content as? DocumentNoteContent) {
                for (index, _) in documentNoteContent.documents.enumerated() {
                    guard documentNoteContent.documents.count > index, texts.count > index else { continue }
                    documentNoteContent.documents[index].transcriptionText = texts[index]
                }
                note.content = documentNoteContent
                Server.update.updateNote(note)
            }
        case .whiteboardNote:
            if var whiteboardNoteConent = (note.content as? WhiteboardNoteContent) {
                for (index, _) in whiteboardNoteConent.whiteboards.enumerated() {
                    guard whiteboardNoteConent.whiteboards.count > index, texts.count > index else { continue }
                    whiteboardNoteConent.whiteboards[index].transcriptionText = texts[index]
                }
                note.content = whiteboardNoteConent
                Server.update.updateNote(note)
            }
        default:
            break
        }
        
        // Dismiss view
        onDismiss()
    }
    
    private func onBack() {
        onDismiss()
    }
}
