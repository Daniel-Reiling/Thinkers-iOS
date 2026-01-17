//
//  RecentNotesMediumFamily.swift
//  WidgetsExtension
//
//  Created by Daniel Reiling on 9/25/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct RecentNotesMediumFamily: View {

    let entry: RecentsNotesTimelineProvider.Entry

    var body: some View {
        VStack {
            ZStack {
                HStack {
                    Text("Most Recent Note")
                    Spacer()
                }
                .padding()
            }
            .background(Color.thinkersPrimary)

            ZStack {
                VStack {
                    Spacer()
                    HStack {
                        Text("Other spacer")
                    }
                    Spacer()
                }
            }
        }
    }
}
