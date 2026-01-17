//
//  TranscriptionTextView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class TranscriptionTextView: UIView {

    // MARK: - UI
    var textView: UILabel = {
        let textView = UILabel()
        textView.font = UIFont.preferredFont(for: .body, weight: .regular)
        textView.numberOfLines = 0
        return textView
    }()

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(withNote note: ThinkersNote) {

        if !note.containsTranscription {
            let timeDiff = Date().timeIntervalSince(note.created)
            let pastFiveMinutes = (timeDiff / 60) > 4
            if pastFiveMinutes {
                textView.text = "ERROR: No text available."
            } else {
                textView.text = "Processing..."
            }
            return
        }

        switch note.noteType {
        case .thinkersNote:
            var transcription: String = ""
            if let transcriptions = note.thinkersTranscriptions {
                for (key, value) in transcriptions.sorted(by: { $0.key < $1.key }) {
                    transcription.append(contentsOf: "--Page \(key)--\n\n\(value)\n")
                }
            }
            textView.text = transcription
        case .documentNote:
            var transcription: String = ""
            if let transcriptions = note.documentTranscriptions {
                for (key, value) in transcriptions.sorted(by: { $0.key < $1.key }) {
                    transcription.append(contentsOf: "--Page \(key)--\n\n\(value)\n")
                }
            }
            textView.text = transcription
        case .whiteboardNote:
            var transcription: String = ""
            if let transcriptions = note.whiteboardTranscriptions {
                for (key, value) in transcriptions.sorted(by: { $0.key < $1.key }) {
                    transcription.append(contentsOf: "--Page \(key)--\n\n\(value)\n")
                }
            }
            textView.text = transcription
        case .audioNote:
            textView.text = note.audioTranscription
        case .videoNote:
            textView.text = note.videoTranscription
        default: textView.text = "No text available"
        }
    }

    // MARK: - Private Methods
    private func setupUI() {
        addSubview(textView)
        textView.addConstraint(fromLeft: 16, toRight: 16)
        textView.addConstraintFromTop(10, toBottom: 10)
    }
}
