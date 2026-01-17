//
//  CustomVideoPlayer.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 10/8/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVKit
import SwiftUI

@available(iOS 14.0, *)
struct CustomVideoPlayer: View {

    let player: AVPlayer
    @Binding var open: Bool

    init(player: AVPlayer, open: Binding<Bool>) {
        self.player = player
        self.player.play()
        self._open = open
    }

    var body: some View {
        ZStack {
            VideoPlayer(player: self.player)
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Button {
                        open = false
                    } label: {
                        VStack {
                            HStack {
                                Image(systemName: "xmark")
                                    .resizable()
                                    .renderingMode(.template)
                                    .frame(width: 15, height: 15)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            Spacer()
                        }
                        .frame(width: 40, height: 40)
                    }
                    .padding()
                    
                    Spacer()
                }
                
                Spacer()
            }
        }
    }
}
