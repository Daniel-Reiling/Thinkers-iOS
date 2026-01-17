//
//  ThinkersNoteProcessor.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 11/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

struct ProcessingInfo {
    var image: UIImage
    var pageType: PageType?
    var title: String?
    var tags: [String]?
    var isThinkersNotebook: Bool?
}

struct ThinkersNoteProcessor {

    typealias ThinkersNoteProcessingCompletion = (NewNoteInformation?) -> Void

    private var pageDetector = PageDetector()
    private var handwritingDetector = HandwritingDetector()

    // MARK: - Public Methods
    func process(images: [UIImage], mlEnabled: Bool, isSubscribed: Bool, completion: @escaping ThinkersNoteProcessingCompletion) {

        // Get the first image for recognition
        guard let firstImage = images.first else {
            completion(nil)
            return
        }

        // Start note info that will be passed through the pipeline
        let processingInfo = ProcessingInfo(image: firstImage)

        // Start process with identifying notebook type
        identifyNotebook(info: processingInfo, completion: completion)
    }

    // MARK: - Private Methods
    private func identifyNotebook(info: ProcessingInfo, completion: @escaping ThinkersNoteProcessingCompletion) {

        guard let pageType = pageDetector.detectPage(info.image) else {
            completion(nil)
            return
        }

        var updatedInfo = info
        updatedInfo.pageType = pageType

        Logger.log(level: .debug, "Detected page type: \(pageType.rawValue)")

        switch pageType {
        case .other: parseOtherNotebookTitle(info: updatedInfo, completion: completion)
        case .versionOneNotebook:
            updatedInfo.isThinkersNotebook = true
            parseThinkersNotebookTitle(info: updatedInfo, completion: completion)
        case .newNotebook:
            updatedInfo.isThinkersNotebook = true
            parseNewNotebookTitle(info: updatedInfo, completion: completion)
        }
    }

    /// For thinkers notebooks we need to check for title and tags after title
    private func parseThinkersNotebookTitle(info: ProcessingInfo, completion: @escaping ThinkersNoteProcessingCompletion) {

        var updatedInfo = info

        // Get cropped image of title
        NotebookPageDetector().detectSectionsInNotebook(info.image) { notebookSectionDetectionResult in

            switch notebookSectionDetectionResult {
            case .failure(let error):
                Logger.log(level: .warn, "Could not detect notebook title section: \(error.localizedDescription)")
                handleResults(info: updatedInfo, completion: completion)
            case .success(let notebookSectionDetectionResult):

                // Found title image, now try to find handwriting in title image
                if let titleImage = notebookSectionDetectionResult.titleImage {

                    HandwritingDetector().detectText(inImage: titleImage) { handwritingResult in

                        switch handwritingResult {
                        case .failure(let error):
                            Logger.log(level: .warn, "Could not get text recognized due to reason: \(error.localizedDescription)")
                            handleResults(info: updatedInfo, completion: completion)
                        case .success(let title):

                            // Process text to get both title and tags
                            if let processingResult = SpellChecker.processV2(title) {
                                updatedInfo.title = processingResult.title
                                updatedInfo.tags = processingResult.tags
                                handleResults(info: updatedInfo, completion: completion)
                            }
                        }
                    }
                } else {
                    handleResults(info: updatedInfo, completion: completion)
                }
            }
        }
    }

    private func parseNewNotebookTitle(info: ProcessingInfo, completion: @escaping ThinkersNoteProcessingCompletion) {

        var updatedInfo = info

        // Get cropped image of title
        NotebookPageDetector().detectSectionsInNewNotebook(info.image) { notebookSectionDetectionResult in

            switch notebookSectionDetectionResult {
            case .failure(let error):
                Logger.log(level: .warn, "Could not detect notebook title section: \(error.localizedDescription)")
                handleResults(info: updatedInfo, completion: completion)
            case .success(let notebookSectionDetectionResult):

                // Found title image, now try to find handwriting in title image
                if let titleImage = notebookSectionDetectionResult.titleImage {

                    Server.storage.uploadRandomImageForTesting(titleImage)

                    HandwritingDetector().detectText(inImage: titleImage) { handwritingResult in

                        switch handwritingResult {
                        case .failure(let error):
                            Logger.log(level: .warn, "Could not get text recognized due to reason: \(error.localizedDescription)")
                            handleResults(info: updatedInfo, completion: completion)
                        case .success(let title):

                            // Process text to get both title and tags
                            if let processingResult = SpellChecker.processV3(title) {
                                updatedInfo.title = processingResult.title
                                updatedInfo.tags = processingResult.tags
                                handleResults(info: updatedInfo, completion: completion)
                            }
                        }
                    }
                } else {
                    handleResults(info: updatedInfo, completion: completion)
                }
            }
        }
    }

    /// Other notebooks get title recognition in the form of ##<TITLE>##
    private func parseOtherNotebookTitle(info: ProcessingInfo, completion: @escaping ThinkersNoteProcessingCompletion) {
        handwritingDetector.detectText(inImage: info.image) { result in
            switch result {
            case .success(let detectedText):
                var updatedInfo = info
                updatedInfo.title = getTitleFromOtherNotebookText(detectedText)
                handleResults(info: updatedInfo, completion: completion)
            case .failure:
                completion(nil)
            }
        }
    }

    private func handleResults(info: ProcessingInfo, completion: @escaping ThinkersNoteProcessingCompletion) {
        var notebookInfo = NewNoteInformation()
        notebookInfo.title = info.title
        notebookInfo.systemTags = info.tags
        notebookInfo.isThinkersNotebook = info.isThinkersNotebook
        completion(notebookInfo)
    }
}

// MARK: - Title parsing
extension ThinkersNoteProcessor {

    private func getTitleFromOtherNotebookText(_ text: String) -> String? {

        // Try and parse out the ## title ##
        guard let regex = try? NSRegularExpression(pattern: "(?<=\\#)[^()]{1,20}(?=\\#)") else { return nil }
        let range = NSRange(location: 0, length: text.utf16.count)

        print("🚨 TEXT: \n \(text)")
        if let firstMatchRange = regex.firstMatch(in: text, options: [], range: range)?.range {
            let myNSString = text as NSString
            let titleString = myNSString.substring(with: firstMatchRange)
            let trimmedUpTitleString = titleString.doubleHashTagTitleCleanup
            let spellCheckedString = SpellChecker.spellCheck(trimmedUpTitleString)
            print("🚨 First Match: \(spellCheckedString)")
            return spellCheckedString
        }

        return nil
    }
}

extension String {

    var doubleHashTagTitleCleanup: String {
        return self.replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "#", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: .symbols)
            .trimmingCharacters(in: CharacterSet(charactersIn: "0123456789."))
            .capitalized
    }
}
