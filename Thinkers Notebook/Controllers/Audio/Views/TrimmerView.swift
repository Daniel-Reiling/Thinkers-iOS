//
//  TrimmerView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 29/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import Foundation

public protocol TrimmerViewDelegate: class {
    func didChangePositionBar(_ playerTime: CMTime)
    func positionBarStoppedMoving(_ playerTime: CMTime)
}

public class TrimmerView: AVAssetTimeSelector {
    var mainColor: UIColor = UIColor.systemOrange {
        didSet {
            updateMainColor()
        }
    }
    
    var handleColor: UIColor = UIColor.gray {
        didSet {
            updateHandleColor()
        }
    }
    
    var positionBarColor: UIColor = UIColor.black {
        didSet {
            positionBar.backgroundColor = positionBarColor
        }
    }
    
    var maskColor: UIColor = UIColor.white {
        didSet {
            leftMaskView.backgroundColor = maskColor
            rightMaskView.backgroundColor = maskColor
        }
    }
    
    // MARK: Interface
    
    weak var delegate: TrimmerViewDelegate?
    
    // MARK: Subviews
    
    private (set) var waveView = AudioVisualizationView()
    private let trimView = UIView()
    private let leftHandleView = HandlerView()
    private let rightHandleView = HandlerView()
    private let positionBar = UIView()
    private let leftHandleKnob = UIImageView(image: Asset.leftArrow.image)
    private let rightHandleKnob = UIImageView(image: Asset.rightArrow.image)
    private let leftMaskView = UIView()
    private let rightMaskView = UIView()
    
    // MARK: Constraints
    
    private var currentLeftConstraint: CGFloat = 0
    private var currentRightConstraint: CGFloat = 0
    private var leftConstraint: NSLayoutConstraint?
    private var rightConstraint: NSLayoutConstraint?
    private var positionConstraint: NSLayoutConstraint?
    
    private let handleWidth: CGFloat = 10
    public var minDuration: Double = 2
    
    // MARK: - View & constraints configurations
    
    override func setupSubviews() {
        super.setupSubviews()
        layer.cornerRadius = 2
        layer.masksToBounds = true
        backgroundColor = UIColor.clear
        layer.zPosition = 1
        setupWaveView()
        setupTrimmerView()
        setupHandleView()
        setupMaskView()
        setupPositionBar()
        setupGestures()
        updateMainColor()
        updateHandleColor()
    }
    
    override func constrainAssetPreview() {
        NSLayoutConstraint.activate([
            assetPreview.leftAnchor.constraint(equalTo: leftAnchor, constant: handleWidth),
            assetPreview.rightAnchor.constraint(equalTo: rightAnchor, constant: -handleWidth),
            assetPreview.topAnchor.constraint(equalTo: topAnchor),
            assetPreview.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    private func setupWaveView() {
        waveView.backgroundColor = .clear
        addSubview(waveView)
        waveView.addConstraintFill()
    }
    
    private func setupTrimmerView() {
        trimView.layer.borderWidth = 2.0
        trimView.layer.cornerRadius = 2.0
        trimView.translatesAutoresizingMaskIntoConstraints = false
        trimView.isUserInteractionEnabled = false
        addSubview(trimView)
        
        let leftConstraint = trimView.leftAnchor.constraint(equalTo: leftAnchor)
        let rightConstraint = trimView.rightAnchor.constraint(equalTo: rightAnchor)
        NSLayoutConstraint.activate([
            trimView.topAnchor.constraint(equalTo: topAnchor),
            trimView.bottomAnchor.constraint(equalTo: bottomAnchor),
            leftConstraint,
            rightConstraint
        ])
        self.leftConstraint = leftConstraint
        self.rightConstraint = rightConstraint
    }
    
    private func setupHandleView() {
        leftHandleView.isUserInteractionEnabled = true
        leftHandleView.layer.cornerRadius = 2.0
        leftHandleView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(leftHandleView)
        
        NSLayoutConstraint.activate([
            leftHandleView.heightAnchor.constraint(equalTo: heightAnchor),
            leftHandleView.widthAnchor.constraint(equalToConstant: handleWidth),
            leftHandleView.leftAnchor.constraint(equalTo: trimView.leftAnchor),
            leftHandleView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        
        leftHandleKnob.translatesAutoresizingMaskIntoConstraints = false
        leftHandleKnob.isUserInteractionEnabled = true
        leftHandleView.addSubview(leftHandleKnob)

        NSLayoutConstraint.activate([
            leftHandleKnob.centerYAnchor.constraint(equalTo: leftHandleView.centerYAnchor),
            leftHandleKnob.centerXAnchor.constraint(equalTo: leftHandleView.centerXAnchor)
        ])
        
        rightHandleView.isUserInteractionEnabled = true
        rightHandleView.layer.cornerRadius = 2.0
        rightHandleView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rightHandleView)
        
        NSLayoutConstraint.activate([
            rightHandleView.heightAnchor.constraint(equalTo: heightAnchor),
            rightHandleView.widthAnchor.constraint(equalToConstant: handleWidth),
            rightHandleView.rightAnchor.constraint(equalTo: trimView.rightAnchor),
            rightHandleView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        
        rightHandleKnob.translatesAutoresizingMaskIntoConstraints = false
        rightHandleKnob.isUserInteractionEnabled = true
        rightHandleView.addSubview(rightHandleKnob)
        
        NSLayoutConstraint.activate([
            rightHandleKnob.centerYAnchor.constraint(equalTo: rightHandleView.centerYAnchor),
            rightHandleKnob.centerXAnchor.constraint(equalTo: rightHandleView.centerXAnchor)
        ])
    }
    
    private func setupMaskView() {
        
        leftMaskView.isUserInteractionEnabled = false
        leftMaskView.backgroundColor = UIColor.systemGray.withAlphaComponent(0.5)
        leftMaskView.alpha = 0.7
        leftMaskView.translatesAutoresizingMaskIntoConstraints = false
        insertSubview(leftMaskView, belowSubview: leftHandleView)
        
        NSLayoutConstraint.activate([
            leftMaskView.leftAnchor.constraint(equalTo: leftAnchor),
            leftMaskView.bottomAnchor.constraint(equalTo: bottomAnchor),
            leftMaskView.topAnchor.constraint(equalTo: topAnchor),
            leftMaskView.rightAnchor.constraint(equalTo: leftHandleView.centerXAnchor)
        ])
        
        rightMaskView.isUserInteractionEnabled = false
        rightMaskView.backgroundColor = UIColor.systemGray.withAlphaComponent(0.5)
        rightMaskView.alpha = 0.7
        rightMaskView.translatesAutoresizingMaskIntoConstraints = false
        insertSubview(rightMaskView, belowSubview: rightHandleView)
        
        NSLayoutConstraint.activate([
            rightMaskView.rightAnchor.constraint(equalTo: rightAnchor),
            rightMaskView.bottomAnchor.constraint(equalTo: bottomAnchor),
            rightMaskView.topAnchor.constraint(equalTo: topAnchor),
            rightMaskView.leftAnchor.constraint(equalTo: rightHandleView.centerXAnchor)
        ])
    }
    
    private func setupPositionBar() {
        positionBar.frame = CGRect(x: 0, y: 0, width: 2, height: frame.height)
        positionBar.backgroundColor = positionBarColor
        positionBar.center = CGPoint(x: leftHandleView.frame.maxX, y: center.y)
        positionBar.layer.cornerRadius = 1
        positionBar.clipsToBounds = true
        positionBar.translatesAutoresizingMaskIntoConstraints = false
        positionBar.isUserInteractionEnabled = false
        addSubview(positionBar)
        
        let positionConstraint = positionBar.leftAnchor.constraint(equalTo: leftHandleView.rightAnchor, constant: 0)
        NSLayoutConstraint.activate([
            positionBar.centerYAnchor.constraint(equalTo: centerYAnchor),
            positionBar.widthAnchor.constraint(equalToConstant: 2),
            positionBar.heightAnchor.constraint(equalTo: heightAnchor),
            positionConstraint
        ])
        self.positionConstraint = positionConstraint
    }
    
    private func setupGestures() {
        let leftPanGestureRecognizer = UIPanGestureRecognizer(target: self,
                                                              action: #selector(TrimmerView.handlePanGesture))
        leftHandleView.addGestureRecognizer(leftPanGestureRecognizer)
        let rightPanGestureRecognizer = UIPanGestureRecognizer(target: self,
                                                               action: #selector(TrimmerView.handlePanGesture))
        rightHandleView.addGestureRecognizer(rightPanGestureRecognizer)
    }
    
    private func updateMainColor() {
        trimView.layer.borderColor = mainColor.cgColor
        leftHandleView.backgroundColor = mainColor
        rightHandleView.backgroundColor = mainColor
    }
    
    private func updateHandleColor() {
        leftHandleKnob.tintColor = handleColor
        rightHandleKnob.tintColor = handleColor
    }
    
    // MARK: - Trim Gestures
    
    @objc func handlePanGesture(_ gestureRecognizer: UIPanGestureRecognizer) {
        guard let view = gestureRecognizer.view, let superView = gestureRecognizer.view?.superview else { return }
        let isLeftGesture = view == leftHandleView
        switch gestureRecognizer.state {
            
        case .began:
            if isLeftGesture {
                currentLeftConstraint = leftConstraint!.constant
            } else {
                currentRightConstraint = rightConstraint!.constant
            }
            updateSelectedTime(stoppedMoving: false)
        case .changed:
            let translation = gestureRecognizer.translation(in: superView)
            if isLeftGesture {
                updateLeftConstraint(with: translation)
            } else {
                updateRightConstraint(with: translation)
            }
            layoutIfNeeded()
            if let startTime = startTime, isLeftGesture {
                seek(to: startTime)
            } else if let endTime = endTime {
                seek(to: endTime)
            }
            updateSelectedTime(stoppedMoving: false)
            
        case .cancelled, .ended, .failed:
            updateSelectedTime(stoppedMoving: true)
        default: break
        }
    }
    
    private func updateLeftConstraint(with translation: CGPoint) {
        let maxConstraint = max(rightHandleView.frame.origin.x - handleWidth - minimumDistanceBetweenHandle, 0)
        let newConstraint = min(max(0, currentLeftConstraint + translation.x), maxConstraint)
        leftConstraint?.constant = newConstraint
    }
    
    private func updateRightConstraint(with translation: CGPoint) {
        let maxConstraint = min(2 * handleWidth - frame.width + leftHandleView.frame.origin.x + minimumDistanceBetweenHandle, 0)
        let newConstraint = max(min(0, currentRightConstraint + translation.x), maxConstraint)
        rightConstraint?.constant = newConstraint
    }
    
    // MARK: - Asset loading
    
    override func assetDidChange(newAsset: AVAsset?) {
        super.assetDidChange(newAsset: newAsset)
        resetHandleViewPosition()
    }
    
    private func resetHandleViewPosition() {
        leftConstraint?.constant = 0
        rightConstraint?.constant = 0
        layoutIfNeeded()
    }
    
    // MARK: - Time Equivalence
    
    /// Move the position bar to the given time.
    public func seek(to time: CMTime) {
        if let newPosition = getPosition(from: time) {
            
            let offsetPosition = newPosition - assetPreview.contentOffset.x - leftHandleView.frame.origin.x
            let maxPosition = rightHandleView.frame.origin.x - (leftHandleView.frame.origin.x + handleWidth)
                - positionBar.frame.width
            let normalizedPosition = min(max(0, offsetPosition), maxPosition)
            positionConstraint?.constant = normalizedPosition
            layoutIfNeeded()
        }
    }
    
    /// The selected start time for the current asset.
    public var startTime: CMTime? {
        let startPosition = leftHandleView.frame.origin.x + assetPreview.contentOffset.x
        return getTime(from: startPosition)
    }
    
    /// The selected end time for the current asset.
    public var endTime: CMTime? {
        let endPosition = rightHandleView.frame.origin.x + assetPreview.contentOffset.x - handleWidth
        return getTime(from: endPosition)
    }
    
    private func updateSelectedTime(stoppedMoving: Bool) {
        guard let playerTime = positionBarTime else {
            return
        }
        if stoppedMoving {
            delegate?.positionBarStoppedMoving(playerTime)
        } else {
            delegate?.didChangePositionBar(playerTime)
        }
    }
    
    private var positionBarTime: CMTime? {
        let barPosition = positionBar.frame.origin.x + assetPreview.contentOffset.x - handleWidth
        return getTime(from: barPosition)
    }
    
    private var minimumDistanceBetweenHandle: CGFloat {
        guard let asset = asset else { return 0 }
        return CGFloat(minDuration) * assetPreview.contentView.frame.width / CGFloat(asset.duration.seconds)
    }
    
    // MARK: - Scroll View Delegate
    
    public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        updateSelectedTime(stoppedMoving: true)
    }
    
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            updateSelectedTime(stoppedMoving: true)
        }
    }
    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateSelectedTime(stoppedMoving: false)
    }
}

class HandlerView: UIView {
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hitFrame = bounds.insetBy(dx: -20, dy: -20)
        return hitFrame.contains(point) ? self : nil
    }
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let hitFrame = bounds.insetBy(dx: -20, dy: -20)
        return hitFrame.contains(point)
    }
}
