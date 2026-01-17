//
//  QuickCaptureGridTimelineProvider.swift
//  WidgetsExtension
//
//  Created by Daniel Reiling on 9/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import WidgetKit
import SwiftUI

struct QuickCaptureGridTimelineProvider: TimelineProvider {
    
    func placeholder(in context: Context) -> QuickCaptureGridEntry {
        QuickCaptureGridEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (QuickCaptureGridEntry) -> Void) {
        let entry = QuickCaptureGridEntry(date: Date())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuickCaptureGridEntry>) -> Void) {
        let entry = QuickCaptureGridEntry(date: Date())
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

struct QuickCaptureGridEntry: TimelineEntry {
    let date: Date
}
