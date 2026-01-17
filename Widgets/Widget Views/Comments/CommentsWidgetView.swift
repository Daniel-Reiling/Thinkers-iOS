//
//  CommentsWidgetView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import WidgetKit

struct CommentsWidgetView: View {

    @Environment(\.widgetFamily) var family: WidgetFamily
    var entry: CommentsTimelineProvider.Entry

    @ViewBuilder
    var body: some View {
        switch family {
        case .systemMedium: CommentsMediumFamilyView(entry: entry)
        case .systemLarge: CommentsLargeFamilyView(entry: entry)
        default: Text("Widget size not supported")
        }
    }
}
