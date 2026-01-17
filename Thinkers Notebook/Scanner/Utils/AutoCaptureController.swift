//
//  AutoCaptureController.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/18/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

class AutoCaptureController {

    enum Config {
        static let autoCaptureTimeInterval: TimeInterval = 1.0
    }

    // MARK: - Public Properties
    weak var delegate: AutoCaptureControllerDelegate?
    var autoCaptureEnabled = true

    // MARK: - Private Properties
    private var autoCaptureTimer: Timer?
    private var hapticFeedbackTimer: Timer?
    private let generator = UISelectionFeedbackGenerator()
    private var isCountingDown = false

    // MARK: - Public Methods
    func startAutoCaptureTimer() {
        guard !isCountingDown, autoCaptureEnabled else { return }

        DispatchQueue.main.async {
            self.autoCaptureTimer = Timer.scheduledTimer(withTimeInterval: Config.autoCaptureTimeInterval, repeats: false, block: { _ in
                self.delegate?.autoCaptureControllerDidSignalAutoCapture(self)
                self.autoCaptureTimer = nil
            })
        }

        isCountingDown = true
    }

    func stopAutoCaptureTimer() {
        guard isCountingDown else { return }

        autoCaptureTimer?.invalidate()
        autoCaptureTimer = nil

        hapticFeedbackTimer?.invalidate()
        hapticFeedbackTimer = nil

        isCountingDown = false
    }

    func getCountdownValue() -> String? {
        guard isCountingDown else {
            return nil
        }

        guard let timer = autoCaptureTimer else {
            return nil
        }

        let timeLeft = timer.fireDate.timeIntervalSince(Date())

        return "\(Int(timeLeft) + 1)"
    }

    func resetCountdown() {
        stopAutoCaptureTimer()
    }
}
