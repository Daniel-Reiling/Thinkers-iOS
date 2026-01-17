//
//  FreeNotebookPromoView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 12/19/22.
//  Copyright © 2022 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct FreeNotebookPromoView: View {
    
    @Environment(\.openURL) var openURL
    
    @State var showingNotebookInfo = false
    
    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            Text("Free THINKERS Notebook ($29.95 value)")
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Image("promo_1")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(height: 200)
            
            Text("Get a free THINKERS Notebook when you become a paid Annual Subscriber.")
                .multilineTextAlignment(.center)
            
            Button(action: {
                showingNotebookInfo = true
            }, label: {
                HStack {
                    Text("Learn More")
                        .fontWeight(.bold)
                        .padding(.horizontal)
                }
                .frame(minHeight: 50, maxHeight: 50)
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(6)
                .clipped()
            })
            .buttonStyle(PlainButtonStyle())
        }
        .sheet(isPresented: $showingNotebookInfo) {
            NotebookInfoScreen()
        }
    }
}
