//
//  NoteType.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/26/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

enum NoteType: String, CaseIterable {

    case thinkersNote = "NoteTypeThinkers"
    case photoNote = "NoteTypePhoto"
    case documentNote = "NoteTypeDocument"
    case textNote = "NoteTypeText"
    case whiteboardNote = "NoteTypeWhiteboard"
    case audioNote = "NoteTypeAudio"
    case videoNote = "NoteTypeVideo"

    func title() -> String {
        switch self {
        case .thinkersNote: return "Notebook"
        case .audioNote: return "Audio"
        case .videoNote: return "Video"
        case .textNote: return "Text"
        case .photoNote: return "Photo"
        case .whiteboardNote: return "Whiteboard"
        case .documentNote: return "Document"
        }
    }

    func color() -> UIColor {
        switch self {
        case .thinkersNote: return UIColor.primaryColor
        case .audioNote: return UIColor.systemRed
        case .videoNote: return UIColor.systemRed
        case .textNote: return UIColor.systemYellow
        case .photoNote: return UIColor.systemGreen
        case .whiteboardNote: return UIColor.systemPurple
        case .documentNote: return UIColor.systemBlue
        }
    }

    /// Capture option images
    func badge() -> UIImage? {
        switch self {
        case .thinkersNote: return UIImage(named: Asset.captureNotebook.name, in: nil, compatibleWith: nil)
        case .audioNote: return UIImage(named: Asset.captureAudio.name, in: nil, compatibleWith: nil)
        case .videoNote: return UIImage(named: Asset.captureVideo.name, in: nil, compatibleWith: nil)
        case .textNote: return UIImage(named: Asset.captureText.name, in: nil, compatibleWith: nil)
        case .photoNote: return UIImage(named: Asset.capturePhoto.name, in: nil, compatibleWith: nil)
        case .whiteboardNote: return UIImage(named: Asset.captureWhiteboard.name, in: nil, compatibleWith: nil)
        case .documentNote: return UIImage(named: Asset.captureDocument.name, in: nil, compatibleWith: nil)
        }
    }

    /// Asset image name for note preview type images
    func badgeName() -> String {
        switch self {
        case .thinkersNote: return Asset.captureNotebook.name
        case .audioNote: return Asset.captureAudio.name
        case .videoNote: return Asset.captureVideo.name
        case .textNote: return Asset.captureText.name
        case .photoNote: return Asset.capturePhoto.name
        case .whiteboardNote: return Asset.captureWhiteboard.name
        case .documentNote: return Asset.captureDocument.name
        }
    }

    /// Capture option images
    func grayBadge() -> UIImage? {
        switch self {
        case .thinkersNote: return UIImage(named: Asset.captureNotebook.name, in: nil, compatibleWith: nil)
        case .audioNote: return UIImage(named: Asset.captureAudioGray.name, in: nil, compatibleWith: nil)
        case .videoNote: return UIImage(named: Asset.captureVideoGray.name, in: nil, compatibleWith: nil)
        case .textNote: return UIImage(named: Asset.captureTextGray.name, in: nil, compatibleWith: nil)
        case .photoNote: return UIImage(named: Asset.capturePhotoGray.name, in: nil, compatibleWith: nil)
        case .whiteboardNote: return UIImage(named: Asset.captureWhiteboardGray.name, in: nil, compatibleWith: nil)
        case .documentNote: return UIImage(named: Asset.captureDocumentGray.name, in: nil, compatibleWith: nil)
        }
    }

    /// Small icon denoting noteType
    func icon() -> UIImage? {
        switch self {
        case .thinkersNote: return UIImage(named: Asset.notebookNoteIcon.name, in: nil, compatibleWith: nil)
        case .audioNote: return UIImage(named: Asset.audioNoteIcon.name, in: nil, compatibleWith: nil)
        case .videoNote: return UIImage(named: Asset.videoNoteIcon.name, in: nil, compatibleWith: nil)
        case .textNote: return UIImage(named: Asset.textNoteIcon.name, in: nil, compatibleWith: nil)
        case .photoNote: return UIImage(named: Asset.photoNoteIcon.name, in: nil, compatibleWith: nil)
        case .whiteboardNote: return UIImage(named: Asset.whiteboardNoteIcon.name, in: nil, compatibleWith: nil)
        case .documentNote: return UIImage(named: Asset.documentNoteIcon.name, in: nil, compatibleWith: nil)
        }
    }

    /// Image URL for fallback image for sharing social metadata OG image
    func metadataOGImageURL() -> String {
        switch self {
        case .thinkersNote: return GlobalConstants.DefaultSocialMetadataImageURLs.thinkers
        case .audioNote: return GlobalConstants.DefaultSocialMetadataImageURLs.audio
        case .videoNote: return GlobalConstants.DefaultSocialMetadataImageURLs.video
        case .textNote: return GlobalConstants.DefaultSocialMetadataImageURLs.text
        case .photoNote: return GlobalConstants.DefaultSocialMetadataImageURLs.photo
        case .whiteboardNote: return GlobalConstants.DefaultSocialMetadataImageURLs.whiteboard
        case .documentNote: return GlobalConstants.DefaultSocialMetadataImageURLs.document
        }
    }
}
