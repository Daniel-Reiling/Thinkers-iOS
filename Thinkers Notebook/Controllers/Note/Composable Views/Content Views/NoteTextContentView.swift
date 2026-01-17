//
//  NoteTextContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Aztec

class NoteTextContentView: UIView {

    // MARK: - UI
    lazy var textView: TextView = {
        let textView = TextView(defaultFont: UIFont.systemFont(ofSize: 18),
                                      defaultParagraphStyle: .default,
                                      defaultMissingImage: UIImage())
        textView.delegate = self
        textView.setPlaceholder("Enter text")
        textView.isScrollEnabled = false
        return textView
    }()

    // MARK: - Public Properties
    var onTextChanged: ((String) -> Void)?

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(textView)
        textView.addConstraint(fromLeft: 16.0, toRight: 16.0)
        textView.addConstraintFromTop(10.0, toBottom: 10.0)
        textView.addConstraintHeightGreaterOrEuqal(20)

        textView.inputAccessoryView = createToolbar()
    }

    private func createToolbar() -> FormatBar {

        // Make toolbar
        let toolbar = FormatBar()
        toolbar.backgroundColor = .systemGroupedBackground
        toolbar.tintColor = .secondaryLabel
        toolbar.highlightedTintColor = .systemOrange
        toolbar.selectedTintColor = .systemOrange
        toolbar.disabledTintColor = .systemGray4
        toolbar.dividerTintColor = .separator
        toolbar.overflowToggleIcon = UIImage(systemSymbol: .ellipsis)

        // Add items
        toolbar.setDefaultItems(toolbarItems())

        toolbar.barItemHandler = { [weak self] (item) in
            self?.handleAction(for: item)
        }

        let doneButton = UIButton(type: .system)
        doneButton.setTitle("Done", for: .normal)
        doneButton.addTarget(self, action: #selector(onDone), for: .touchUpInside)

        toolbar.trailingItem = doneButton

        return toolbar
    }

    private func toolbarItems() -> [FormatBarItem] {[
        FormatBarItem(image: UIImage(systemSymbol: .textformatSize), identifier: FormattingIdentifier.header1.rawValue),
        FormatBarItem(image: UIImage(systemSymbol: .bold), identifier: FormattingIdentifier.bold.rawValue),
        FormatBarItem(image: UIImage(systemSymbol: .italic), identifier: FormattingIdentifier.italic.rawValue),
        FormatBarItem(image: UIImage(systemSymbol: .underline), identifier: FormattingIdentifier.underline.rawValue),
        FormatBarItem(image: UIImage(systemSymbol: .listBullet), identifier: FormattingIdentifier.unorderedlist.rawValue),
        FormatBarItem(image: UIImage(systemSymbol: .listNumber), identifier: FormattingIdentifier.orderedlist.rawValue)
    ]}

    private func updateToolbar() {
        guard let toolbar = textView.inputAccessoryView as? FormatBar else { return }

        let identifiers: Set<FormattingIdentifier>
        if textView.selectedRange.length > 0 {
            identifiers = textView.formattingIdentifiersSpanningRange(textView.selectedRange)
        } else {
            identifiers = textView.formattingIdentifiersForTypingAttributes()
        }

        toolbar.selectItemsMatchingIdentifiers(identifiers.map({ $0.rawValue }))
    }

    // MARK: - Public Methods
    func configure(withText text: String?) {
        guard let text = text else { return }
        textView.setHTML(text)
        textView.checkPlaceholder()
    }

    // MARK: - Handlers
    @objc func onDone() {
        textView.resignFirstResponder()
    }
}

extension NoteTextContentView {

    func handleAction(for barItem: FormatBarItem) {
        guard let identifier = barItem.identifier, let formattingIdentifier = FormattingIdentifier(rawValue: identifier) else { return }

        switch formattingIdentifier {
        case .header1: textView.toggleHeader(.h1, range: textView.selectedRange)
        case .bold: textView.toggleBold(range: textView.selectedRange)
        case .italic: textView.toggleItalic(range: textView.selectedRange)
        case .underline: textView.toggleUnderline(range: textView.selectedRange)
        case .orderedlist: textView.toggleOrderedList(range: textView.selectedRange)
        case .unorderedlist: textView.toggleUnorderedList(range: textView.selectedRange)
        default: break
        }

        updateToolbar()
    }
}

// MARK: - UITextViewDelegate
extension NoteTextContentView: UITextViewDelegate {

    func textViewDidChange(_ textView: UITextView) {
        textView.checkPlaceholder()
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        onTextChanged?(self.textView.getHTML())
        textView.checkPlaceholder()
    }
}
