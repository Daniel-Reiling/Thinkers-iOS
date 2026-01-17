//
//  FileMetadata.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/7/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct FileMetadata {

    /// Type of the note this file belongs to
    var noteType: NoteType

    /// ID of the note this file belongs to
    var noteID: String

    /// Index of the image in the note itself (e.g. second page of 4 page capture)
    var index: Int?

    /// Date and time which the note was captured
    var createdDate: Date

    /// Tells the backend if it should run machine learning on particular file
    var runMachineLearning: Bool

    enum CodingKeys: String, CodingKey {
        case noteType = "note_type"
        case noteID = "note_id"
        case index = "index"
        case captureDate = "created_date"
        case runMachineLearning = "run_machine_learning"
    }
}

extension FileMetadata {
    var encoded: [String: String] {[
        CodingKeys.noteType.rawValue: noteType.rawValue,
        CodingKeys.noteID.rawValue: noteID,
        CodingKeys.captureDate.rawValue: createdDate.fileMetadataDisplay,
        CodingKeys.index.rawValue: "\(index ?? 0)",
        CodingKeys.runMachineLearning.rawValue: String(runMachineLearning)
    ]}
}
