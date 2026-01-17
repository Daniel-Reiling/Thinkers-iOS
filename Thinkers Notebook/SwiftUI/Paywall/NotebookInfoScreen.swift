//
//  NotebookInfoScreen.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 12/20/22.
//  Copyright © 2022 Thinkers Manifesto. All rights reserved.
//

import SwiftUI

struct NotebookInfoScreen: View {
    
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Image("promo_1")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 260)
                        .frame(width: .infinity)
                    
                    Text("THINKERS Notebook")
                        .font(.largeTitle)
                        .fontWeight(.black)
                        .multilineTextAlignment(.center)
                    
                    VStack(alignment: .leading, spacing: 20) {
                        Text("The perfect companion notebook for the THINKERS App.")
                        
                        BulletView(title: "Premium soft-touch leather cover")
                        BulletView(title: "Executive Size (6.5\" x 8.67\")")
                        BulletView(title: "256 individually numbered pages")
                        BulletView(title: "120 gsm premium paper")
                        BulletView(title: "5mm dot-grid design")
                        BulletView(title: "Lay-flat binding that keeps your pages flat.")
                        BulletView(title: "Limit 1 per paid subscriber; free shipping included in the U.S.A. only.")
                        
                    }
                    .frame(width: .infinity)
                    
                }
                .padding().frame(width: .infinity)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

struct BulletView: View {
    var title: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "circle.fill")
                .resizable()
                .frame(width: 10, height: 10)
            Text(title)
        }
    }
}
