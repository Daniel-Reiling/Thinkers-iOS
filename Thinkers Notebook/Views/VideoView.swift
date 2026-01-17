//
//  VideoView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVKit
import AVFoundation
import UIKit

class VideoView: UIView {

    // MARK: - Public Properties
    var rate: Float = 1.0
    var loop: Bool = false

    // MARK: - Private Properties
    private var avPlayer: AVPlayer?
    private var avPlayerViewController: AVPlayerViewController?

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemBackground
    }

    required public init?(coder aDecoder: NSCoder) {
        fatalError()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        avPlayerViewController?.view.frame = self.bounds
    }

    // MARK: - Public Methods
    func set(_ videoURL: URL, onViewController viewController: UIViewController) {

        let player = AVPlayer(url: videoURL)
        let playerController = AVPlayerViewController()
        playerController.view.backgroundColor = .customSystemBackground
        playerController.videoGravity = .resizeAspect
        playerController.player = player
        playerController.view.frame = self.bounds
        playerController.showsPlaybackControls = false
        playerController.player?.rate = rate
        playerController.player?.play()
        addSubview(playerController.view)
        viewController.addChild(playerController)

        if loop {
            loopVideo(videoPlayer: player)
        }

        avPlayer = player
        avPlayerViewController = playerController
    }

    func loopVideo(videoPlayer: AVPlayer) {
        _ = NotificationCenter.default.addObserver(forName: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: nil, queue: nil) { _ in
            videoPlayer.seek(to: CMTime.zero)
            videoPlayer.play()
        }
    }
}
