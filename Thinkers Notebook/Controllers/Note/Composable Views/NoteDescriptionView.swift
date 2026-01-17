//
//  NoteDescriptionView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteDescriptionView: UIView {

    // MARK: - UI
    private var textView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.preferredFont(for: .body, weight: .regular)
        textView.isScrollEnabled = false
        textView.setPlaceholder("Enter a description...")
        return textView
    }()

    // MARK: - Private Properties
    private var onTextChanged: ((UITextView) -> Void)?
    
    // MARK: - UIView
    init() {
        super.init(frame: .zero)

        textView.delegate = self
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(with text: String?, onTextChanged: @escaping (UITextView) -> Void) {
        self.onTextChanged = onTextChanged
        textView.text = text
        textView.checkPlaceholder()
    }

    // MARK: - Private Methods
    private func setupUI() {
        addSubview(textView)
        textView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        textView.addConstraintFromTop(10.0, toBottom: 10.0)
    }
}

extension NoteDescriptionView: UITextViewDelegate {

    func textViewDidChange(_ textView: UITextView) {
        textView.checkPlaceholder()
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        onTextChanged?(textView)
    }
}
