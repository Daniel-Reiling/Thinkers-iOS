//
//  RecentNotesWidgetView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import WidgetKit

struct RecentNotesWidgetView: View {

    @Environment(\.widgetFamily) var family: WidgetFamily
    var entry: RecentsNotesTimelineProvider.Entry

    @ViewBuilder
    var body: some View {
        switch family {
        case .systemSmall: RecentNotesSmallFamilyView(entry: entry)
        case .systemMedium: RecentNotesMediumFamily(entry: entry)
        default: Text("Not sure..")
        }
    }
}
