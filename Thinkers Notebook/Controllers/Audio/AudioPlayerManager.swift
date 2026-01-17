//
//  AudioPlayerManager.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import AVFoundation

final class AudioPlayerManager: NSObject {
	static let shared = AudioPlayerManager()

	var isRunning: Bool {
		guard let audioPlayer = self.audioPlayer, audioPlayer.isPlaying else {
			return false
		}
		return true
	}

    var audioPlayer: AVAudioPlayer?
	private var audioMeteringLevelTimer: Timer?

	// MARK: - Reinit and play from the beginning

	func play(at url: URL, with audioVisualizationTimeInterval: TimeInterval = 0.05, from: TimeInterval?) throws -> TimeInterval {
		if AudioRecorderManager.shared.isRunning {
			print("Audio Player did fail to start: AVFoundation is recording")
			throw AudioErrorType.alreadyRecording
		}

		if self.isRunning {
			print("Audio Player did fail to start: already playing a file")
			throw AudioErrorType.alreadyPlaying
		}

		if !URL.checkPath(url.path) {
			print("Audio Player did fail to start: file doesn't exist")
			throw AudioErrorType.audioFileWrongPath
		}

		try self.audioPlayer = AVAudioPlayer(contentsOf: url)
        self.setupPlayer(with: audioVisualizationTimeInterval, from: from)
		print("Started to play sound")

		return self.audioPlayer!.duration
	}

	func play(_ data: Data, with audioVisualizationTimeInterval: TimeInterval = 0.05, from: TimeInterval) throws -> TimeInterval {
		try self.audioPlayer = AVAudioPlayer(data: data)
        self.setupPlayer(with: audioVisualizationTimeInterval, from: from)
		print("Started to play sound")

		return self.audioPlayer!.duration
	}
	
    private func setupPlayer(with audioVisualizationTimeInterval: TimeInterval, from: TimeInterval?) {
		if let player = self.audioPlayer {
            if let from = from {
                player.currentTime = from
            }
			player.play()
			player.isMeteringEnabled = true
			player.delegate = self
			
			self.audioMeteringLevelTimer = Timer.scheduledTimer(timeInterval: audioVisualizationTimeInterval, target: self,
				selector: #selector(AudioPlayerManager.timerDidUpdateMeter), userInfo: nil, repeats: true)
		}
	}

	// MARK: - Resume and pause current if exists
    
    func move(_ value: TimeInterval) throws -> (TimeInterval, TimeInterval) {
        guard let player = audioPlayer else {
            throw AudioErrorType.internalError
        }
        let currentTime = player.currentTime
        let newValue = currentTime + value
        player.currentTime = newValue > player.duration ? player.duration : newValue
        
        return (player.currentTime, player.duration)
    }
    
    func rewind() throws {
        if self.audioPlayer?.play() == false {
            throw AudioErrorType.internalError
        }
        
        print("Seek to 0")
        self.audioPlayer!.currentTime = 0
    }

	func resume(from: TimeInterval?) throws -> TimeInterval {
        if let from = from {
            self.audioPlayer?.currentTime = from
        }
		if self.audioPlayer?.play() == false {
			print("Audio Player did fail to resume for internal reason")
			throw AudioErrorType.internalError
		}

		print("Resumed sound")
		return self.audioPlayer!.duration - self.audioPlayer!.currentTime
	}

	func pause() throws {
		if !self.isRunning {
			print("Audio Player did fail to start: there is nothing currently playing")
			throw AudioErrorType.notCurrentlyPlaying
		}

		self.audioPlayer?.pause()
		print("Paused current playing sound")
	}

	func stop() throws {
		if !self.isRunning {
			print("Audio Player did fail to stop: there is nothing currently playing")
			throw AudioErrorType.notCurrentlyPlaying
		}
		
		self.audioPlayer?.stop()
		print("Audio player stopped")
	}
	
	// MARK: - Private

	@objc private func timerDidUpdateMeter() {
		if self.isRunning {
			self.audioPlayer!.updateMeters()
			let averagePower = self.audioPlayer!.averagePower(forChannel: 0)
			let percentage: Float = pow(10, (0.05 * averagePower))
			NotificationCenter.default.post(
                name: .audioPlayerManagerMeteringLevelDidUpdate,
                object: self,
                userInfo: [
                    audioPercentageUserInfoKey: percentage,
                    lengthKey: self.audioPlayer!.currentTime
                ]
            )
		}
	}
}

extension AudioPlayerManager: AVAudioPlayerDelegate {
	func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
		NotificationCenter.default.post(name: .audioPlayerManagerMeteringLevelDidFinish, object: self)
	}
}

extension Notification.Name {
	static let audioPlayerManagerMeteringLevelDidUpdate = Notification.Name("AudioPlayerManagerMeteringLevelDidUpdateNotification")
	static let audioPlayerManagerMeteringLevelDidFinish = Notification.Name("AudioPlayerManagerMeteringLevelDidFinishNotification")
}
