//
//  SpellChecker.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/12/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct SpellChecker {

    struct ThinkersNotebookTitleParsingResult {
        var title: String?
        var tags: [String]?
    }

    static func processNoteTitle(_ noteTitle: String) -> ThinkersNotebookTitleParsingResult? {

        var title = noteTitle

        // Remove words printed on notebook
        if let range = title.range(of: "TITLE", options: .caseInsensitive) {
           title.removeSubrange(range)
        }

        if let range = title.range(of: "DATE", options: .caseInsensitive) {
           title.removeSubrange(range)
        }

        if let range = title.range(of: "TAGS", options: .caseInsensitive) {
           title.removeSubrange(range)
        }

        let adjustedTitle = spellCheck(title)

        var result = ThinkersNotebookTitleParsingResult()
        result.title = adjustedTitle

        return result
    }

    static func processV2(_ noteTitle: String) -> ThinkersNotebookTitleParsingResult? {

        var title = noteTitle

        // Remove words printed on notebook
        if let range = title.range(of: "TITLE", options: .caseInsensitive) {
           title.removeSubrange(range)
        }

        if let range = title.range(of: "DATE", options: .caseInsensitive) {
           title.removeSubrange(range)
        }

        if let range = title.range(of: "TAGS", options: .caseInsensitive) {
           title.removeSubrange(range)
        }

        // Split title into sections starting separated by '#'
        let sections = title.split(separator: "#")

        var finalTitle: String?
        var tags: [String] = []
        for index in 0..<sections.count {
            let section = sections[index]

            if index == 0 {
                let adjustedTitle = spellCheck(String(section))
                finalTitle = adjustedTitle
            } else {
                // Tags
                tags.append(String(section).tagRepresentation)
            }
        }

        var result = ThinkersNotebookTitleParsingResult()
        result.title = finalTitle
        result.tags = tags.isEmpty ? nil : tags

        return result
    }

    static func processV3(_ noteTitle: String) -> ThinkersNotebookTitleParsingResult? {

        var title = noteTitle

        // Split title into sections starting separated by '#'
        let sections = title.split(separator: "#")

        var finalTitle: String?
        var tags: [String] = []
        for index in 0..<sections.count {
            let section = sections[index]

            if index == 0 {
                let adjustedTitle = spellCheck(String(section))
                finalTitle = adjustedTitle
            } else {
                // Tags
                tags.append(String(section).tagRepresentation)
            }
        }

        var result = ThinkersNotebookTitleParsingResult()
        result.title = finalTitle
        result.tags = tags.isEmpty ? nil : tags

        return result
    }

    static func spellCheck(_ text: String) -> String {

        var adjustedTitle = text.capitalized.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\n", with: " ")

        // Spell check words
        let words = adjustedTitle.split(separator: " ")

        // Run spell check through the words to make sure they are real words
        for word in words {
            if !isReal(word: String(word)) {
                if let fixedWord = replaceWithCorrectWord(word: String(word)) {
                    adjustedTitle = adjustedTitle.replacingOccurrences(of: String(word), with: fixedWord)
                }
            }
        }

        // Check one more time to make sure we have real words
        for word in adjustedTitle.split(separator: " ") {
            if !isReal(word: String(word)) {
                return text
            }
        }

        return adjustedTitle
    }

    static func isReal(word: String) -> Bool {
        let checker = UITextChecker()
        let range = NSRange(location: 0, length: word.utf16.count)
        let misspelledRange = checker.rangeOfMisspelledWord(in: word, range: range, startingAt: 0, wrap: false, language: "en")

        return misspelledRange.location == NSNotFound
    }

    static func replaceWithCorrectWord(word: String) -> String? {
        let checker = UITextChecker()
        let range = NSRange(location: 0, length: word.utf16.count)
        let guesses = checker.guesses(forWordRange: range, in: word, language: "en")
        return guesses?.first
    }
}

extension String {
    var tagRepresentation: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\n", with: " ").lowercased()
    }
}
