//
//  Date+Format.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension Date {

    var nextSubscriptionRenewalFormat: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yyyy"
        return formatter.string(from: self)
    }

    var noteDateTimeDisplay: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        if calendar.isDateInToday(self) {
            formatter.dateFormat = "h:mma"
            return "Today, \(formatter.string(from: self))"
        } else {
            formatter.dateFormat = "MMMM d, yyyy, h:mma"
            return formatter.string(from: self)
        }
    }

    var noteDateDisplay: String {
        let formatter = DateFormatter()
        let calendar = Calendar.current

        if calendar.isDateInToday(self) {
            formatter.dateFormat = "h:mma"
            return "Today, \(formatter.string(from: self))"
        } else {
            formatter.dateFormat = "MMMM d, yyyy"
            return formatter.string(from: self)
        }
    }

    var dateAndTimeDisplay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy, h:mma"
        return formatter.string(from: self)
    }

    var monthDayDisplay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: self)
    }

    var timeDisplay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mma"
        return formatter.string(from: self)
    }

    /// e.g. Jul 9, 2020
    var readableDateDisplayShort: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: self)
    }

    /// e.g. 20200308
    var fileMetadataDisplay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        return formatter.string(from: self)
    }

    func currentTimeMillis() -> Int64! {
        Int64(self.timeIntervalSince1970 * 1_000)
    }
}
