//
//  Chronometer.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

public final class Chronometer: NSObject {
	private var timer: Timer?
	private var timeInterval: TimeInterval = 1.0

	public var isPlaying = false
	public var timerCurrentValue: TimeInterval = 0.0

	public var timerDidUpdate: ((TimeInterval) -> Void)?
	public var timerDidComplete: (() -> Void)?

	public init(withTimeInterval timeInterval: TimeInterval = 0.0) {
		super.init()

		self.timeInterval = timeInterval
	}

	public func start(shouldFire fire: Bool = true) {
		self.timer = Timer(timeInterval: self.timeInterval, target: self, selector: #selector(Chronometer.timerDidTrigger), userInfo: nil, repeats: true)
        RunLoop.main.add(self.timer!, forMode: .default)
		self.timer?.fire()
		self.isPlaying = true
	}

	public func pause() {
		self.timer?.invalidate()
		self.timer = nil
		self.isPlaying = false
	}

	public func stop() {
		self.isPlaying = false
		self.timer?.invalidate()
		self.timer = nil
		self.timerCurrentValue = 0.0
		self.timerDidComplete?()
        RunLoop.main.cancelPerform(#selector(Chronometer.timerDidTrigger), target: self, argument: nil)
	}
    
    deinit {
        self.timer?.invalidate()
        self.timer = nil
    }

	// MARK: - Private

	@objc fileprivate func timerDidTrigger() {
		self.timerDidUpdate?(self.timerCurrentValue)
		self.timerCurrentValue += self.timeInterval
	}
}
