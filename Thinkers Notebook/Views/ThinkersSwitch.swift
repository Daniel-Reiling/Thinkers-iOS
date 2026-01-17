//
//  ThinkersSwitch.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

class ThinkersSwitch: UIControl {

    // MARK: - UI
    var blurredBackground: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .regular)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.isUserInteractionEnabled = false
        return blurView
    }()

    var defaultBackground: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemFill
        view.isUserInteractionEnabled = false
        return view
    }()

    // MARK: - Public Properties
    var isOn: Bool = false {
        didSet {
            stateDidChange()
        }
    }

    var isStretchEnable: Bool = true

    var borderWidth: CGFloat = 2 {
        didSet {
            trackLayer.borderWidth = borderWidth
            layoutSublayers(of: layer)
        }
    }

    var trackTopBottomPadding: CGFloat = 0 {
        didSet {
            layoutSublayers(of: layer)
        }
    }

    var contentLeadingTrailingPadding: CGFloat = 1 {
        didSet {
            layoutSublayers(of: layer)
        }
    }

    var thumbRadiusPadding: CGFloat = 0 {
        didSet {
            layoutThumbLayer(for: layer.bounds)
        }
    }

    var onTintColor: UIColor = UIColor(red: 0, green: 122/255, blue: 1, alpha: 1) {
        didSet {
            trackLayer.backgroundColor = getBackgroundColor()
        }
    }

    var offTintColor: UIColor = UIColor(white: 0.922, alpha: 1) {
        didSet {
            trackLayer.backgroundColor = getBackgroundColor()
            (offContentLayer as? CATextLayer)?.foregroundColor = offTintColor.cgColor
        }
    }

    var thumbTintColor: UIColor = .white {
        didSet {
            thumbLayer.backgroundColor = thumbTintColor.cgColor
            (onContentLayer as? CATextLayer)?.foregroundColor = thumbTintColor.cgColor
        }
    }

    var onImage: CGImage? {
        didSet {
            addOnImageLayerIfNeeded()
        }
    }

    var offImage: CGImage? {
        didSet {
            addOffImageLayerIfNeeded()
        }
    }

    override var intrinsicContentSize: CGSize {
        return CGSize(width: 59, height: 31)
    }

    let trackLayer = CALayer()
    let innerLayer = CALayer()
    let thumbLayer = CALayer()

    var onImageLayer: CALayer?
    var onContentLayer: CALayer? {
        willSet {
            onContentLayer?.removeFromSuperlayer()
        }
        didSet {
            layoutOnContentLayer(for: layer.bounds)
        }
    }

    var offImageLayer: CALayer?
    var offContentLayer: CALayer? {
        willSet {
            offContentLayer?.removeFromSuperlayer()
        }
        didSet {
            layoutOffContentLayer(for: layer.bounds)
        }
    }

    var onValueChanged: ((Bool) -> Void)?

    // MARK: - Private Properties
    private let contentsLayer = CALayer()
    private var isTouchDown: Bool = false
    private var isBlurred: Bool = false

    // MARK: - Initializers
    convenience init(blurred: Bool = false) {
        self.init(frame: .zero)
        isBlurred = blurred
        controlDidLoad()
        frame.size = intrinsicContentSize
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIView
    override func layoutSubviews() {
        super.layoutSubviews()

        blurredBackground.frame = bounds
        defaultBackground.frame = bounds

        layer.cornerRadius = frame.size.height / 2
        clipsToBounds = true
    }

    func controlDidLoad() {

        if isBlurred {
            addSubview(blurredBackground)
        } else {
            addSubview(defaultBackground)
        }

        layer.addSublayer(trackLayer)
        layer.addSublayer(innerLayer)
        layer.addSublayer(contentsLayer)
        layer.addSublayer(thumbLayer)

        trackLayer.backgroundColor = getBackgroundColor()
        trackLayer.borderColor = UIColor.clear.cgColor
        trackLayer.borderWidth = borderWidth

        contentsLayer.masksToBounds = true

        thumbLayer.backgroundColor = thumbTintColor.cgColor
        thumbLayer.shadowColor = UIColor.gray.cgColor
        thumbLayer.shadowRadius = 2
        thumbLayer.shadowOpacity = 0.4
        thumbLayer.shadowOffset = CGSize(width: 0.75, height: 2)
        thumbLayer.contentsGravity = .resizeAspect

        addTouchHandlers()

        layoutSublayers(of: layer)

        onImage = Asset.bulbLogo.image.cgImage
        offImage = Asset.bulbLogo.image.cgImage
        onTintColor = UIColor.systemOrange
        offTintColor = UIColor.clear
    }

    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: layer)
        layoutTrackLayer(for: layer.bounds)
        layoutInnerLayer(for: layer.bounds)
        layoutThumbLayer(for: layer.bounds)
        contentsLayer.frame = layer.bounds
        layoutOffContentLayer(for: layer.bounds)
        layoutOnContentLayer(for: layer.bounds)
    }

    func layoutTrackLayer(for bounds: CGRect) {
        trackLayer.frame = bounds.insetBy(dx: trackTopBottomPadding, dy: trackTopBottomPadding)
        trackLayer.cornerRadius = trackLayer.bounds.height / 2
    }

    func layoutInnerLayer(for bounds: CGRect) {
        let inset = borderWidth + trackTopBottomPadding
        let isInnerHidden = isOn || (isTouchDown && isStretchEnable)
        innerLayer.frame = isInnerHidden
            ? CGRect(origin: trackLayer.position, size: .zero)
            : bounds.insetBy(dx: inset, dy: inset)
        innerLayer.cornerRadius = isInnerHidden
            ? 0
            : bounds.height / 2 - inset
    }

    func layoutThumbLayer(for bounds: CGRect) {
        let size = getThumbSize()
        let origin = getThumbOrigin(for: size.width)
        thumbLayer.frame = CGRect(origin: origin, size: size)
        thumbLayer.cornerRadius = size.height / 2
    }

    func layoutOffContentLayer(for bounds: CGRect) {

        let size = getContentLayerSize(for: offContentLayer)
        let leading = contentLeadingTrailingPadding + borderWidth

        let yPoint = borderWidth
        let xPoint = bounds.width - size.width - leading

        let origin = CGPoint(x: xPoint, y: yPoint)
        let scale: CGFloat = !isOn ? 0.55 : 0

        offContentLayer?.frame = CGRect(origin: origin, size: size)

        offImageLayer?.frame = offContentLayer?.bounds ?? CGRect.zero
        offImageLayer?.opacity = !isOn ? 1 : 0
        offImageLayer?.transform = CATransform3DMakeScale(scale, scale, scale)
    }

    func layoutOnContentLayer(for bounds: CGRect) {

        let size = getContentLayerSize(for: thumbLayer)
        let scale: CGFloat = isOn ? 0.55 : 0
        let opacity: Float = isOn ? 1 : 0

        onContentLayer?.frame = CGRect(origin: thumbLayer.bounds.origin, size: size)

        onImageLayer?.frame = onContentLayer?.bounds ?? CGRect.zero
        onImageLayer?.opacity = opacity
        onImageLayer?.transform = CATransform3DMakeScale(scale, scale, scale)
    }

    func stateDidChange() {
        trackLayer.backgroundColor = getBackgroundColor()
        trackLayer.borderWidth = isOn ? 0 : borderWidth
    }

    func setOn(_ isOn: Bool, animated: Bool) {
        CATransaction.begin()
        CATransaction.setDisableActions(!animated)
        self.isOn = isOn
        layoutSublayers(of: layer)
        sendActions(for: .valueChanged)
        CATransaction.commit()
    }

    func setBlurred(_ isBlurred: Bool) {
        self.isBlurred = isBlurred

        if isBlurred {
            defaultBackground.removeFromSuperview()
            insertSubview(blurredBackground, at: 0)
        } else {
            blurredBackground.removeFromSuperview()
            insertSubview(defaultBackground, at: 0)
        }

        offContentLayer?.backgroundColor = isBlurred ? UIColor.lightGray.cgColor : UIColor.white.cgColor
    }

    // MARK: - Touches
    private func addTouchHandlers() {
        addTarget(self, action: #selector(touchDown), for: [.touchDown, .touchDragEnter])
        addTarget(self, action: #selector(touchUp), for: [.touchUpInside])
        addTarget(self, action: #selector(touchEnded), for: [.touchDragExit, .touchCancel])

        let leftSwipeGesture = UISwipeGestureRecognizer(target: self, action: #selector(swipeLeftRight(_:)))
        leftSwipeGesture.direction = [.left]
        addGestureRecognizer(leftSwipeGesture)

        let rightSwipeGesture = UISwipeGestureRecognizer(target: self, action: #selector(swipeLeftRight(_:)))
        rightSwipeGesture.direction = [.right]
        addGestureRecognizer(rightSwipeGesture)
    }

    @objc
    private func swipeLeftRight(_ gesture: UISwipeGestureRecognizer) {
        let canLeftSwipe = isOn && gesture.direction == .left
        let canRightSwipe = !isOn && gesture.direction == .right
        guard canLeftSwipe || canRightSwipe else { return }
        touchUp()
    }

    @objc
    private func touchDown() {
        isTouchDown = true
        layoutSublayers(of: layer)
    }

    @objc
    private func touchUp() {
        isOn.toggle()
        touchEnded()

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        onValueChanged?(isOn)
    }

    @objc
    private func touchEnded() {
        isTouchDown = false
        layoutSublayers(of: layer)
    }

    // MARK: - Layout Helper
    final func getBackgroundColor() -> CGColor {
        return (isOn ? onTintColor : offTintColor).cgColor
    }

    final func getThumbSize() -> CGSize {
        let height = bounds.height - 2 * (borderWidth + thumbRadiusPadding)
        let width = (isTouchDown && isStretchEnable) ? height * 1.2 : height
        return CGSize(width: width, height: height)
    }

    final func getThumbOrigin(for width: CGFloat) -> CGPoint {
        let inset = borderWidth + thumbRadiusPadding
        let xPoint = isOn ? bounds.width - width - inset : inset
        return CGPoint(x: xPoint, y: inset)
    }

    final func getContentLayerSize(for layer: CALayer?) -> CGSize {
        let inset = 2 * (borderWidth + trackTopBottomPadding)
        let diameter = bounds.height - inset
        if let textLayer = layer as? CATextLayer {
            return textLayer.preferredFrameSize()
        }
        return CGSize(width: diameter, height: diameter)
    }

    // MARK: - Content Layers
    private func addOnImageLayerIfNeeded() {

        guard let image = onImage else {
            onContentLayer?.removeFromSuperlayer()
            onContentLayer = nil
            onImageLayer = nil
            return
        }

        let layer = CALayer()
        layer.contentsGravity = .resizeAspect
        layer.contentsScale = UIScreen.main.scale
        layer.backgroundColor = UIColor.systemOrange.cgColor

        let imageLayer = CALayer()
        imageLayer.contentsGravity = .resizeAspect
        imageLayer.contentsScale = UIScreen.main.scale
        imageLayer.contents = image
        layer.mask = imageLayer

        thumbLayer.addSublayer(layer)
        onContentLayer = layer
        onImageLayer = imageLayer
    }

    private func addOffImageLayerIfNeeded() {

        guard let image = offImage else {
            offContentLayer?.removeFromSuperlayer()
            offContentLayer = nil
            offImageLayer = nil
            return
        }

        let layer = CALayer()
        layer.contentsGravity = .resizeAspect
        layer.contentsScale = UIScreen.main.scale
        layer.backgroundColor = isBlurred ? UIColor.lightGray.cgColor : UIColor.white.cgColor

        let imageLayer = CALayer()
        imageLayer.contentsGravity = .resizeAspect
        imageLayer.contentsScale = UIScreen.main.scale
        imageLayer.contents = image
        layer.mask = imageLayer

        contentsLayer.addSublayer(layer)
        offContentLayer = layer
        offImageLayer = imageLayer
    }
}
