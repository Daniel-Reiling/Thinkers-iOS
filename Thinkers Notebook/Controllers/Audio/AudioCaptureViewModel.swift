//
//  AudioCaptureViewModel.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

struct SoundRecord {
    var audioFilePathLocal: URL?
    var meteringLevels: [Float]?
}

final class AudioCaptureViewModel {
    var audioVisualizationTimeInterval: TimeInterval = 0.05 // Time interval between each metering bar representation

    var currentAudioRecord: SoundRecord?
    var isPlaying = false

    var audioMeteringLevelUpdate: ((Float) -> Void)?
    var currentTimeDidUpdate: ((Double) -> Void)?
    var audioDidFinish: (() -> Void)?

    init() {
        // notifications update metering levels
        NotificationCenter.default.addObserver(self, selector: #selector(AudioCaptureViewModel.didReceiveMeteringLevelUpdate),
                                               name: .audioPlayerManagerMeteringLevelDidUpdate, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(AudioCaptureViewModel.didReceiveMeteringLevelUpdate),
                                               name: .meteringLevelDidUpdateNotification, object: nil)

        // notifications audio finished
        NotificationCenter.default.addObserver(self, selector: #selector(AudioCaptureViewModel.didFinishRecordOrPlayAudio),
                                               name: .audioPlayerManagerMeteringLevelDidFinish, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(AudioCaptureViewModel.didFinishRecordOrPlayAudio),
                                               name: .meteringLevelDidFinishNotification, object: nil)
    }

    // MARK: - Recording

    func askAudioRecordingPermission(completion: ((Bool) -> Void)? = nil) {
        return AudioRecorderManager.shared.askPermission(completion: completion)
    }

    func startRecording(completion: @escaping (SoundRecord?, Error?) -> Void) {
        AudioRecorderManager.shared.startRecording(with: self.audioVisualizationTimeInterval, completion: { [weak self] url, error in
            guard let url = url else {
                completion(nil, error!)
                return
            }

            self?.currentAudioRecord = SoundRecord(audioFilePathLocal: url, meteringLevels: [])
            print("sound record created at url \(url.absoluteString))")
            completion(self?.currentAudioRecord, nil)
        })
    }
    
    func goForward() throws -> (currentTime: TimeInterval, duration: TimeInterval) {
        try AudioPlayerManager.shared.move(15.0)
    }
    
    func goBackward() throws -> (currentTime: TimeInterval, duration: TimeInterval) {
        try AudioPlayerManager.shared.move(-15.0)
    }

    func stopRecording() throws {
        try AudioRecorderManager.shared.stopRecording()
    }

    func resetRecording() throws {
        try AudioRecorderManager.shared.reset()
        self.isPlaying = false
        self.currentAudioRecord = nil
    }

    // MARK: - Playing

    func startPlaying(from: TimeInterval? = nil) throws -> TimeInterval {
        guard let currentAudioRecord = self.currentAudioRecord else {
            throw AudioErrorType.audioFileWrongPath
        }

        if self.isPlaying {
            return try AudioPlayerManager.shared.resume(from: from)
        } else {
            guard let audioFilePath = currentAudioRecord.audioFilePathLocal else {
                fatalError("tried to unwrap audio file path that is nil")
            }

            self.isPlaying = true
            return try AudioPlayerManager.shared.play(at: audioFilePath, with: self.audioVisualizationTimeInterval, from: from)
        }
    }

    func pausePlaying() throws {
        try AudioPlayerManager.shared.pause()
    }

    // MARK: - Notifications Handling

    @objc private func didReceiveMeteringLevelUpdate(_ notification: Notification) {
        guard
            let percentage = notification.userInfo![audioPercentageUserInfoKey] as? Float,
            let currentTime = notification.userInfo![lengthKey] as? Double
        else { return }
        self.audioMeteringLevelUpdate?(percentage)
        self.currentTimeDidUpdate?(currentTime)
    }

    @objc private func didFinishRecordOrPlayAudio(_ notification: Notification) {
        self.audioDidFinish?()
    }
}
