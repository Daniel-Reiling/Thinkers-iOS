//
//  Widgets.swift
//  Widgets
//
//  Created by Daniel Reiling on 9/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import WidgetKit
import SwiftUI

struct QuickCaptureWidget: Widget {

    let kind: String = GlobalConstants.WidgetKind.quickCaptureWidget

    var body: some WidgetConfiguration {
        IntentConfiguration(kind: kind, intent: QuickCaptureWidgetConfigurationIntent.self, provider: QuickCaptureTimelineProvider()) { entry in
            QuickCaptureView(entry: entry)
        }
        .configurationDisplayName("Quick Capture")
        .description("Quickly capture new ideas.")
        .supportedFamilies([.systemSmall])
    }
}

struct QuickCaptureGridWidget: Widget {

    let kind: String = GlobalConstants.WidgetKind.quickCaptureGridWidget

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuickCaptureGridTimelineProvider()) { entry in
            QuickCaptureGridView(entry: entry)
        }
        .configurationDisplayName("Quick Capture")
        .description("Quickly capture new ideas.")
        .supportedFamilies([.systemMedium])
    }
}

struct RecentNotesWidget: Widget {

    let kind: String = GlobalConstants.WidgetKind.recentNotesWidget

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RecentsNotesTimelineProvider()) { entry in
            RecentNotesWidgetView(entry: entry)
        }
        .configurationDisplayName("Recent Notes")
        .description("Quickly access your most recent notes.")
        .supportedFamilies([.systemSmall])
    }
}

struct CommentsWidget: Widget {

    let kind: String = GlobalConstants.WidgetKind.commentsWidget

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CommentsTimelineProvider()) { entry in
            CommentsWidgetView(entry: entry)
        }
        .configurationDisplayName("Comments")
        .description("See most recent comments on your shared notes.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

@main
struct ThinkersAppWidgets: WidgetBundle {

    @WidgetBundleBuilder
    var body: some Widget {
        QuickCaptureWidget()
        QuickCaptureGridWidget()
        RecentNotesWidget()
        CommentsWidget()
    }
}
