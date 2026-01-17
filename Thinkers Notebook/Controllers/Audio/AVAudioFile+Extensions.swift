//
//  AVAudioFile+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVFoundation

extension AVAudioFile {
	func buffer() throws -> [[Float]] {
		let format = AVAudioFormat(commonFormat: .pcmFormatFloat32,
								   sampleRate: self.fileFormat.sampleRate,
								   channels: self.fileFormat.channelCount,
								   interleaved: false)
		let buffer = AVAudioPCMBuffer(pcmFormat: format!, frameCapacity: UInt32(self.length))!
		try self.read(into: buffer, frameCount: UInt32(self.length))
		return self.analyze(buffer: buffer)
	}

	private func analyze(buffer: AVAudioPCMBuffer) -> [[Float]] {
		let channelCount = Int(buffer.format.channelCount)
		let frameLength = Int(buffer.frameLength)
		var result = Array(repeating: [Float](repeatElement(0, count: frameLength)), count: channelCount)
		for channel in 0..<channelCount {
			for sampleIndex in 0..<frameLength {
				let sqrtV = sqrt(buffer.floatChannelData![channel][sampleIndex*buffer.stride]/Float(buffer.frameLength))
				let dbPower = 20 * log10(sqrtV)
				result[channel][sampleIndex] = dbPower
			}
		}
		print(result)
		return result
	}
}
