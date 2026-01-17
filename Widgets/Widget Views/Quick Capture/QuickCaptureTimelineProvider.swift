//
//  QuickCaptureTimelineProvider.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import WidgetKit
import SwiftUI

struct QuickCaptureTimelineProvider: IntentTimelineProvider {

    typealias Entry = QuickCaptureEntry
    typealias Intent = QuickCaptureWidgetConfigurationIntent

    func placeholder(in context: Context) -> QuickCaptureEntry {
        QuickCaptureEntry(date: Date(), captureType: .unknown)
    }

    func getSnapshot(for configuration: QuickCaptureWidgetConfigurationIntent, in context: Context, completion: @escaping (QuickCaptureEntry) -> Void) {
        let entry = QuickCaptureEntry(date: Date(), captureType: configuration.captureType)
        completion(entry)
    }

    func getTimeline(for configuration: QuickCaptureWidgetConfigurationIntent, in context: Context, completion: @escaping (Timeline<QuickCaptureEntry>) -> Void) {
        let entry = QuickCaptureEntry(date: Date(), captureType: configuration.captureType)
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }
}

struct QuickCaptureEntry: TimelineEntry {
    let date: Date
    let captureType: QuickCaptureType
}
