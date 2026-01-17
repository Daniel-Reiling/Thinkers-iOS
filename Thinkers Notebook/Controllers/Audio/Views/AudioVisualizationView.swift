//
//  AudioVisualizationView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import UIKit
import CoreGraphics

final class AudioVisualizationView: BaseNibView {
    
    // MARK: - Types
    enum AudioVisualizationMode {
		case read
		case write
	}

	private enum LevelBarType {
		case upper
		case lower
		case single
	}
    
    // MARK: - Public Properties
    var audioVisualizationMode: AudioVisualizationMode = .read
    
    // MARK: - Private Properties
    private var playChronometer: Chronometer?
    
    private let gradientStartColor = #colorLiteral(red: 0.6549019608, green: 0.6549019608, blue: 0.6549019608, alpha: 1)
    private let gradientEndColor = #colorLiteral(red: 0.6549019608, green: 0.6549019608, blue: 0.6549019608, alpha: 1)

    var info: (currentTime: TimeInterval, duration: TimeInterval) = (.zero, .zero) {
        didSet {
            playChronometer?.timerCurrentValue = info.currentTime
            currentGradientPercentage = Float(info.currentTime) / Float(info.duration)
        }
    }
    
    var duration: CMTime = .zero {
        didSet {
            setNeedsDisplay()
        }
    }
    
    var drawScaleView: Bool = false {
        didSet {
            setNeedsDisplay()
        }
    }

    var meteringLevelBarWidth: CGFloat = 2.0 {
		didSet {
			setNeedsDisplay()
		}
	}
    var meteringLevelBarInterItem: CGFloat = 1.0 {
		didSet {
			setNeedsDisplay()
		}
	}
    var meteringLevelBarCornerRadius: CGFloat = 0.0 {
		didSet {
			setNeedsDisplay()
		}
	}
    var meteringLevelBarSingleStick: Bool = false {
		didSet {
			setNeedsDisplay()
		}
	}
    var audioCurrentTimeUpdate: ((Double) -> Void)?

    var audioVisualizationTimeInterval: TimeInterval = 0.05
    var currentGradientPercentage: Float? {
        didSet {
            setNeedsDisplay()
        }
    }

	private var meteringLevelsArray: [Float] = []
	private var meteringLevelsClusteredArray: [Float] = []

	private var currentMeteringLevelsArray: [Float] {
		if !meteringLevelsClusteredArray.isEmpty {
			return meteringLevelsClusteredArray
		}
		return meteringLevelsArray
	}

	public var meteringLevels: [Float]? {
		didSet {
			if let meteringLevels = self.meteringLevels {
				meteringLevelsClusteredArray = meteringLevels
				currentGradientPercentage = 0.0
				_ = scaleSoundDataToFitScreen()
			}
		}
	}
    
    public var image: UIImage? {
        UIGraphicsBeginImageContextWithOptions(bounds.size, isOpaque, 0)
        defer { UIGraphicsEndImageContext() }
        drawHierarchy(in: bounds, afterScreenUpdates: true)
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    public func imageForItem(at url: URL, completion: @escaping (UIImage?) -> Void) {
        loadMeteringLevels(from: url) {
            self.meteringLevels = $0
            DispatchQueue.main.async {
                completion(self.image)
            }
        }
    }
    
    public static func imageWith(size: CGSize = CGSize(width: 100, height: 100),
                                 url: URL,
                                 completion: @escaping (UIImage?) -> Void) {
        
        let view = AudioVisualizationView(frame: CGRect(x: 0,
                                                        y: 0,
                                                        width: size.width,
                                                        height: size.height))
        view.imageForItem(at: url, completion: completion)
    }
    
    // MARK: - Initializers
	override public init(frame: CGRect) {
		super.init(frame: frame)
	}

	required public init?(coder aDecoder: NSCoder) {
		super.init(coder: aDecoder)
	}
    
    deinit {
        playChronometer?.stop()
    }
    
    // MARK: - UIView
    override func draw(_ rect: CGRect) {
        super.draw(rect)

        guard let context = UIGraphicsGetCurrentContext() else { return }

        drawLevelBarsMaskAndGradient(inContext: context)

        if drawScaleView {
            drawScaleView(inContext: context, for: rect)
        }
    }

    // MARK: - Public Methods
	public func reset() {
		self.meteringLevels = nil
		self.currentGradientPercentage = nil
		self.meteringLevelsClusteredArray.removeAll()
		self.meteringLevelsArray.removeAll()
		self.setNeedsDisplay()
	}

	// MARK: - Record Mode Handling
	public func add(meteringLevel: Float) {
		guard self.audioVisualizationMode == .write else {
			return
		}

		self.meteringLevelsArray.append(meteringLevel)
		self.setNeedsDisplay()
	}

	public func scaleSoundDataToFitScreen() -> [Float] {
		if self.meteringLevelsArray.isEmpty {
			return []
		}

		self.meteringLevelsClusteredArray.removeAll()
		var lastPosition: Int = 0

		for index in 0..<self.maximumNumberBars {
			let position: Float = Float(index) / Float(self.maximumNumberBars) * Float(self.meteringLevelsArray.count)
			var hValue: Float = 0.0

			if self.maximumNumberBars > self.meteringLevelsArray.count && floor(position) != position {
				let low: Int = Int(floor(position))
				let high: Int = Int(ceil(position))

				if high < self.meteringLevelsArray.count {
					hValue = self.meteringLevelsArray[low] + ((position - Float(low)) * (self.meteringLevelsArray[high] - self.meteringLevelsArray[low]))
				} else {
					hValue = self.meteringLevelsArray[low]
				}
			} else {
				for nestedIndex in lastPosition...Int(position) {
					hValue += self.meteringLevelsArray[nestedIndex]
				}
				let stepsNumber = Int(1 + position - Float(lastPosition))
				hValue /= Float(stepsNumber)
			}

			lastPosition = Int(position)
			self.meteringLevelsClusteredArray.append(hValue)
		}
        
		self.setNeedsDisplay()
		return self.meteringLevelsClusteredArray
	}

	// MARK: - Play Mode Handling

    public func loadMeteringLevels(from url: URL, completion: @escaping ([Float]?) -> Void) {
        AudioContext.load(fromAudioURL: url) { [weak self] audioContext in
            guard let audioContext = audioContext else {
                fatalError("Couldn't create the audioContext")
            }
            self?.audioVisualizationMode = .write
            self?.meteringLevelsArray = audioContext.render()
            DispatchQueue.main.async {
                self?.setNeedsLayout()
                let values = self?.scaleSoundDataToFitScreen()
                self?.audioVisualizationMode = .read
                self?.setNeedsDisplay()
                completion(values)
            }
        }
    }
    
    public func setMeteringLevels(_ levels: [Float]) {
        audioVisualizationMode = .write
        meteringLevelsArray = levels
        
        DispatchQueue.main.async {
            self.setNeedsLayout()
            _ = self.scaleSoundDataToFitScreen()
            self.audioVisualizationMode = .read
        }
    }

	public func play(from url: URL) {
        audioVisualizationMode = .read
		AudioContext.load(fromAudioURL: url) { audioContext in
			guard let audioContext = audioContext else {
				return
			}
			self.meteringLevels = audioContext.render()
			self.play(for: 2)
		}
	}

	public func play(for duration: TimeInterval) {
        audioVisualizationMode = .read
		if let currentChronometer = self.playChronometer {
			currentChronometer.start() // resume current
			return
		}

		self.playChronometer = Chronometer(withTimeInterval: self.audioVisualizationTimeInterval)
        self.playChronometer?.timerCurrentValue = info.currentTime
		self.playChronometer?.start(shouldFire: false)

		self.playChronometer?.timerDidUpdate = { [weak self] timerDuration in
            
			guard let this = self else {
				return
			}

			if timerDuration >= duration {
				this.stop()
				return
			}
            this.audioCurrentTimeUpdate?(timerDuration)
			this.currentGradientPercentage = Float(timerDuration) / Float(duration)
		}
	}

	public func pause() {
		self.playChronometer?.pause()
	}

	public func stop() {
		self.playChronometer?.stop()
		self.playChronometer = nil

		self.currentGradientPercentage = 1.0
		self.setNeedsDisplay()
		self.currentGradientPercentage = nil
	}
    
    private func drawScaleView(inContext context: CGContext, for rect: CGRect) {
        context.saveGState()
        
        context.setFillColor(UIColor.clear.cgColor)
        context.fill(rect)
        
        let width = rect.size.width
        var originX = rect.origin.x + 8.0
        let length = CGFloat(CMTimeGetSeconds(duration))
        let padding: CGFloat = max(width / length, 52.0)
        let space: CGFloat = width / padding
        let delta: CGFloat = Float(length / space).rounded(digits: 2).cgFloat
        let margin: CGFloat = 16.0
        var time: CGFloat = 0.0
        while originX < width {
            let minutes = Int(time) / 60 % 60
            let seconds = Int(time) % 60
            let value = String(format: "%02i:%02i", minutes, seconds)
            drawText(context: context,
                     text: value,
                     point: CGPoint(x: originX, y: rect.maxY - margin),
                     align: .left,
                     attributes: [
                        .font: UIFont.systemFont(ofSize: 11, weight: .regular),
                        .foregroundColor: Asset.audioWaveScaleText.color
                ]
            )
            context.setLineWidth(1.0)
            context.setStrokeColor(Asset.audioWaveScaleText.color.withAlphaComponent(0.1).cgColor)
            context.move(to: CGPoint(x: originX + margin, y: 0))
            context.addLine(to: CGPoint(x: originX + margin, y: rect.maxY - margin))
            context.strokePath()
            originX += padding
            time += delta
        }
        context.restoreGState()
    }
    
    func drawText(context: CGContext,
                  text: String,
                  point: CGPoint,
                  align: NSTextAlignment,
                  attributes: [NSAttributedString.Key: Any]?) {
        var point = point
        
        if align == .center {
            point.x -= text.size(withAttributes: attributes).width / 2.0
        } else if align == .right {
            point.x -= text.size(withAttributes: attributes).width
        }
        
        UIGraphicsPushContext(context)
        (text as NSString).draw(at: point, withAttributes: attributes)
        UIGraphicsPopContext()
    }

	// MARK: - Mask + Gradient
	private func drawLevelBarsMaskAndGradient(inContext context: CGContext) {
        
		if currentMeteringLevelsArray.isEmpty {
			return
		}

		context.saveGState()

		UIGraphicsBeginImageContextWithOptions(frame.size, false, 0.0)

		let maskContext = UIGraphicsGetCurrentContext()
		UIColor.black.set()

		self.drawMeteringLevelBars(inContext: maskContext!)

		let mask = UIGraphicsGetCurrentContext()?.makeImage()
		UIGraphicsEndImageContext()

		context.clip(to: self.bounds, mask: mask!)

		self.drawGradient(inContext: context)

		context.restoreGState()
	}

	private func drawGradient(inContext context: CGContext) {
		if self.currentMeteringLevelsArray.isEmpty {
			return
		}

		context.saveGState()

		let startPoint = CGPoint(x: 0.0, y: self.centerY)
		var endPoint = CGPoint(x: self.xLeftMostBar() + self.meteringLevelBarWidth, y: self.centerY)

		if let gradientPercentage = self.currentGradientPercentage {
			endPoint = CGPoint(x: self.frame.size.width * CGFloat(gradientPercentage), y: self.centerY)
		}

		let colorSpace = CGColorSpaceCreateDeviceRGB()
		let colorLocations: [CGFloat] = [0.0, 1.0]
		let colors = [self.gradientStartColor.cgColor, self.gradientEndColor.cgColor]

		let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: colorLocations)

		context.drawLinearGradient(gradient!, start: startPoint, end: endPoint, options: CGGradientDrawingOptions(rawValue: 0))

		context.restoreGState()

		if self.currentGradientPercentage != nil {
			self.drawPlainBackground(inContext: context, fillFromXCoordinate: endPoint.x)
		}
	}

	private func drawPlainBackground(inContext context: CGContext, fillFromXCoordinate xCoordinate: CGFloat) {
		context.saveGState()

		let squarePath = UIBezierPath()

        squarePath.move(to: CGPoint(x: 0.0, y: 0.0))
		squarePath.addLine(to: CGPoint(x: xCoordinate, y: 0.0))
		squarePath.addLine(to: CGPoint(x: xCoordinate, y: self.frame.size.height))
        squarePath.addLine(to: CGPoint(x: 0.0, y: self.frame.size.height))

		squarePath.close()
		squarePath.addClip()

        #colorLiteral(red: 0.9921568627, green: 0.462745098, blue: 0.1333333333, alpha: 1).setFill()
		squarePath.fill()
        
        context.restoreGState()
        
        let squarePath1 = UIBezierPath()
        
        squarePath1.move(to: CGPoint(x: xCoordinate, y: 0.0))
        squarePath1.addLine(to: CGPoint(x: frame.size.width, y: 0.0))
        squarePath1.addLine(to: CGPoint(x: frame.size.width, y: frame.size.height))
        squarePath1.addLine(to: CGPoint(x: xCoordinate, y: frame.size.height))
        
        squarePath1.close()
        squarePath1.addClip()
        
        #colorLiteral(red: 0.6549019608, green: 0.6549019608, blue: 0.6549019608, alpha: 1).setFill()
        squarePath1.fill()
	}

	// MARK: - Bars
	private func drawMeteringLevelBars(inContext context: CGContext) {
		let offset = max(self.currentMeteringLevelsArray.count - self.maximumNumberBars, 0)

		for index in offset..<self.currentMeteringLevelsArray.count {
			if self.meteringLevelBarSingleStick {
				self.drawBar(index - offset, meteringLevelIndex: index, levelBarType: .single, context: context)
			} else {
				self.drawBar(index - offset, meteringLevelIndex: index, levelBarType: .upper, context: context)
				self.drawBar(index - offset, meteringLevelIndex: index, levelBarType: .lower, context: context)
			}
		}
	}

	private func drawBar(_ barIndex: Int, meteringLevelIndex: Int, levelBarType: LevelBarType, context: CGContext) {
		context.saveGState()

		var barRect: CGRect

		let xPointForMeteringLevel = self.xPointForMeteringLevel(barIndex)
		let heightForMeteringLevel = self.heightForMeteringLevel(self.currentMeteringLevelsArray[meteringLevelIndex])

		switch levelBarType {
		case .upper:
			barRect = CGRect(x: xPointForMeteringLevel,
							 y: self.centerY - heightForMeteringLevel,
							 width: self.meteringLevelBarWidth,
							 height: heightForMeteringLevel)
		case .lower:
			barRect = CGRect(x: xPointForMeteringLevel,
							 y: self.centerY,
							 width: self.meteringLevelBarWidth,
							 height: heightForMeteringLevel)
		case .single:
			barRect = CGRect(x: xPointForMeteringLevel,
							 y: self.centerY - heightForMeteringLevel,
							 width: self.meteringLevelBarWidth,
							 height: heightForMeteringLevel * 2)
		}

		let barPath: UIBezierPath = UIBezierPath(roundedRect: barRect, cornerRadius: self.meteringLevelBarCornerRadius)

		UIColor.black.set()
		barPath.fill()

		context.restoreGState()
	}

	// MARK: - Points Helpers
	private var centerY: CGFloat {
		return self.frame.size.height / 2.0
	}

	private var maximumBarHeight: CGFloat {
		return self.frame.size.height
	}

	private var maximumNumberBars: Int {
		return Int(self.frame.size.width / (self.meteringLevelBarWidth + self.meteringLevelBarInterItem))
	}

	private func xLeftMostBar() -> CGFloat {
		return self.xPointForMeteringLevel(min(self.maximumNumberBars - 1, self.currentMeteringLevelsArray.count - 1))
	}

	private func heightForMeteringLevel(_ meteringLevel: Float) -> CGFloat {
		return CGFloat(meteringLevel) * self.maximumBarHeight * 2
	}

	private func xPointForMeteringLevel(_ atIndex: Int) -> CGFloat {
		return CGFloat(atIndex) * (self.meteringLevelBarWidth + self.meteringLevelBarInterItem)
	}
}

fileprivate extension Float {
    func rounded(digits: Int) -> Float {
        let multiplier = pow(10.0, Float(digits))
        return (self * multiplier).rounded() / multiplier
    }
}
