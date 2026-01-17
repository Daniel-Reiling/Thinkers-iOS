//
//  NoteAnnotation.swift
//  Thinkers Notebook
//
//  Created by Grave Walker on 8/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import MapKit

class NoteAnnotation: NSObject, MKAnnotation {

    // This property must be key-value observable, which the `@objc dynamic` attributes provide.
    @objc dynamic var coordinate: CLLocationCoordinate2D

    // Note title
    var title: String? {
        return note.name
    }

    var note: ThinkersNote

    init(note: ThinkersNote, coordinate: CLLocationCoordinate2D) {
        self.coordinate = coordinate
        self.note = note
    }
}
