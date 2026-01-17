//
//  NoteHeaderView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteHeaderView: UIView {

    // MARK: - UI
    private var titleTextView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.preferredFont(for: .title2, weight: .bold)
        textView.autocapitalizationType = .words
        textView.isScrollEnabled = false
        return textView
    }()

    // MARK: - Private Properties
    private var onTextEditingCompleted: ((UITextView) -> Void)?

    // MARK: - UIView
    init() {
        super.init(frame: .zero)

        titleTextView.delegate = self
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(with title: String?, onTextChanged: @escaping (UITextView) -> Void) {
        onTextEditingCompleted = onTextChanged
        titleTextView.text = title
    }

    // MARK: - Private Methods
    private func setupUI() {
        addSubview(titleTextView)
        titleTextView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        titleTextView.addConstraintFromTop(4.0, toBottom: 4.0)
    }
}

extension NoteHeaderView: UITextViewDelegate {
    func textViewDidEndEditing(_ textView: UITextView) {
        onTextEditingCompleted?(textView)
    }
}
