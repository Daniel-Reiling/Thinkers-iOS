//
//  NoteImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit
import Aztec
import Kingfisher
import AVKit

class NoteImageView: BaseKingfisherImageView {

    // MARK: - Private Properties
    private let noteTypeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private lazy var aztecTextView: TextView = {
        let textView = TextView(defaultFont: UIFont.systemFont(ofSize: 10), defaultParagraphStyle: .default, defaultMissingImage: UIImage())
        textView.isHidden = true
        textView.backgroundColor = .secondarySystemBackground
        return textView
    }()

    // MARK: - Initializers
    init(isSmall: Bool = false) {
        super.init(frame: CGRect.zero)
        setupUI(for: isSmall)
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    // MARK: - Public Methods
    func configure(withNote note: ThinkersNote?) {

        cancelAndReset()
        reset()

        guard let note = note else { return }

        if let imageName = note.imageThumbnailPath {
            setImage(withStorageName: imageName, downsampling: .medium, transition: .fade)
        } else if let text = note.htmlText() {

            backgroundColor = .secondarySystemBackground

            if text == "" {
                aztecTextView.setHTML("Empty Note")
            } else if let strippedText = text.stripOutHtml() {
                aztecTextView.setHTML(strippedText)
            }

            aztecTextView.isHidden = false
        } else if note.imageThumbnailPath == nil && note.noteType == .audioNote {
            backgroundColor = .secondarySystemBackground
            image = Asset.audioWave.image
            tintColor = .systemOrange
        }

        noteTypeImageView.image = note.noteType.badge()
    }

    func configure(_ tempNote: TemporaryOnboardingNote) {

        noteTypeImageView.image = tempNote.type.badge()

        switch tempNote.type {
        case .thinkersNote, .photoNote, .documentNote, .whiteboardNote:
            image = tempNote.images?.first
        case .audioNote:
            guard let urlString = tempNote.audioFileURL, let url = URL(string: urlString) else { return }
            AudioVisualizationView.imageWith(url: url) { [weak self] image in
                guard let self = self else { return }
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.image = image
                }
            }
        case .videoNote:
            guard let urlString = tempNote.videoFileURL, let url = URL(string: urlString) else { return }
            AVAsset(url: url).generateThumbnail { [weak self] image in
                guard let self = self else { return }
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.image = image
                }
            }
        default:
            break
        }

    }

    // MARK: - Private Methods
    private func setupUI(for isSmall: Bool = false) {
        backgroundColor = .systemGray
        contentMode = .scaleAspectFill

        clipsToBounds = true

        addSubview(aztecTextView)
        aztecTextView.addConstraintFill()

        addSubview(noteTypeImageView)

        NSLayoutConstraint.activate([
            noteTypeImageView.widthAnchor.constraint(equalTo: self.widthAnchor, multiplier: 0.25),
            noteTypeImageView.heightAnchor.constraint(equalTo: noteTypeImageView.widthAnchor),
            noteTypeImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -4.0),
            noteTypeImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -4.0)
        ])
    }

    private func reset() {
        aztecTextView.isHidden = true
        backgroundColor = nil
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
