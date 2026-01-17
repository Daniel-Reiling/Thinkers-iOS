//
//  WelcomeScreen.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/16/24.
//  Copyright © 2024 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import AppTrackingTransparency

struct WelcomeScreen: View {
    
    let onCompleted: () -> Void
    
    var body: some View {
        VStack {
            Image("mockup_1")
                .resizable()
                .aspectRatio(contentMode: .fit)
            
            Spacer()
            
            VStack {
                Image("thinkers_header")
                
                Text("Capture, organize, and collaborate like never before.")
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.vertical)
            
            Spacer()
            
            HStack {
                Spacer()
                Image("app_rating_banner")
                    .resizable()
                    .aspectRatio(contentMode: .fit)

                Spacer()
                Image("notes_created_banner")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                Spacer()
            }
            .frame(height: 80)
            
            Spacer()
            
            FullWidthButton(title: "Get Started", onPress: onCompleted)
                .padding(.top)
        }
        .padding()
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                PermissionManager.shared.requestAppTrackingTransparancy()
            }
        }
    }

}

#Preview {
    WelcomeScreen(onCompleted: {})
}
