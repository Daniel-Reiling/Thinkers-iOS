//
//  AVAssetTimeSelector.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 29/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import Foundation

public class AVAssetTimeSelector: UIView, UIScrollViewDelegate {
    
    let assetPreview = AssetVideoScrollView()
    
    public var maxDuration: Double = 15 {
        didSet {
            assetPreview.maxDuration = maxDuration
        }
    }
    
    public var asset: AVAsset? {
        didSet {
            assetDidChange(newAsset: asset)
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupSubviews()
    }
    
    func setupSubviews() {
        setupAssetPreview()
        constrainAssetPreview()
    }
    
    public func regenerateThumbnails() {
        if let asset = asset {
            assetPreview.regenerateThumbnails(for: asset)
        }
    }
    
    // MARK: - Asset Preview
    
    func setupAssetPreview() {
        self.translatesAutoresizingMaskIntoConstraints = false
        assetPreview.translatesAutoresizingMaskIntoConstraints = false
        assetPreview.delegate = self
        addSubview(assetPreview)
    }
    
    func constrainAssetPreview() {
        NSLayoutConstraint.activate(assetPreview.addConstraintFill())
    }
    
    func assetDidChange(newAsset: AVAsset?) {
        if let asset = newAsset {
            assetPreview.regenerateThumbnails(for: asset)
        }
    }
    
    // MARK: - Time & Position Equivalence
    
    var durationSize: CGFloat {
        return assetPreview.contentSize.width
    }
    
    func getTime(from position: CGFloat) -> CMTime? {
        guard let asset = asset else {
            return nil
        }
        let normalizedRatio = max(min(1, position / durationSize), 0)
        let positionTimeValue = Double(normalizedRatio) * Double(asset.duration.value)
        return CMTime(value: Int64(positionTimeValue), timescale: asset.duration.timescale)
    }
    
    func getPosition(from time: CMTime) -> CGFloat? {
        guard let asset = asset else {
            return nil
        }
        let timeRatio = CGFloat(time.value) * CGFloat(asset.duration.timescale) /
            (CGFloat(time.timescale) * CGFloat(asset.duration.value))
        return timeRatio * durationSize
    }
}

class AssetVideoScrollView: UIScrollView {
    
    private var widthConstraint: NSLayoutConstraint?
    
    let contentView = UIView()
    public var maxDuration: Double = 15
    private var generator: AVAssetImageGenerator?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubviews()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupSubviews()
    }
    
    private func setupSubviews() {
        
        backgroundColor = .clear
        showsVerticalScrollIndicator = false
        showsHorizontalScrollIndicator = false
        clipsToBounds = true
        
        contentView.backgroundColor = .clear
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.tag = -1
        addSubview(contentView)
        
        contentView.leftAnchor.constraint(equalTo: leftAnchor).isActive = true
        contentView.topAnchor.constraint(equalTo: topAnchor).isActive = true
        contentView.bottomAnchor.constraint(equalTo: bottomAnchor).isActive = true
        widthConstraint = contentView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 1.0)
        widthConstraint?.isActive = true
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        contentSize = contentView.bounds.size
    }
    
    internal func regenerateThumbnails(for asset: AVAsset) {
        let newContentSize = setContentSize(for: asset)
        print(asset.duration)
        guard let thumbnailSize = getThumbnailFrameSize(from: asset), thumbnailSize.width != 0 else {
            print("Could not calculate the thumbnail size.")
            return
        }
        
        generator?.cancelAllCGImageGeneration()
        removeFormerThumbnails()
 
        let visibleThumbnailsCount = Int(ceil(frame.width / thumbnailSize.width))
        let thumbnailCount = Int(ceil(newContentSize.width / thumbnailSize.width))
        addThumbnailViews(thumbnailCount, size: thumbnailSize)
        let timesForThumbnail = getThumbnailTimes(for: asset, numberOfThumbnails: thumbnailCount)
        generateImages(for: asset, at: timesForThumbnail, with: thumbnailSize, visibleThumnails: visibleThumbnailsCount)
    }
    
    private func getThumbnailFrameSize(from asset: AVAsset) -> CGSize? {
        guard let track = asset.tracks(withMediaType: AVMediaType.video).first else { return nil}
        
        let assetSize = track.naturalSize.applying(track.preferredTransform)
        
        let height = frame.height
        let ratio = assetSize.width / assetSize.height
        let width = height * ratio
        return CGSize(width: abs(width), height: abs(height))
    }
    
    private func removeFormerThumbnails() {
        contentView.subviews.forEach({ $0.removeFromSuperview() })
    }
    
    private func setContentSize(for asset: AVAsset) -> CGSize {
        
        let contentWidthFactor = CGFloat(max(1, asset.duration.seconds / maxDuration))
        widthConstraint?.isActive = false
        widthConstraint = contentView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: contentWidthFactor)
        widthConstraint?.isActive = true
        layoutIfNeeded()
        return contentView.bounds.size
    }
    
    private func addThumbnailViews(_ count: Int, size: CGSize) {
        
        for index in 0..<count {
            
            let thumbnailView = UIImageView(frame: CGRect.zero)
            thumbnailView.clipsToBounds = true
            
            let viewEndX = CGFloat(index) * size.width + size.width
            
            if viewEndX > contentView.frame.width {
                thumbnailView.frame.size = CGSize(width: size.width + (contentView.frame.width - viewEndX), height: size.height)
                thumbnailView.contentMode = .scaleAspectFill
            } else {
                thumbnailView.frame.size = size
                thumbnailView.contentMode = .scaleAspectFit
            }
            
            thumbnailView.frame.origin = CGPoint(x: CGFloat(index) * size.width, y: 0)
            thumbnailView.tag = index
            contentView.addSubview(thumbnailView)
        }
    }
    
    private func getThumbnailTimes(for asset: AVAsset, numberOfThumbnails: Int) -> [NSValue] {
        let timeIncrement = (asset.duration.seconds * 1000) / Double(numberOfThumbnails)
        var timesForThumbnails = [NSValue]()
        for index in 0..<numberOfThumbnails {
            let cmTime = CMTime(value: Int64(timeIncrement * Float64(index)), timescale: 1000)
            let nsValue = NSValue(time: cmTime)
            timesForThumbnails.append(nsValue)
        }
        return timesForThumbnails
    }
    
    private func generateImages(for asset: AVAsset, at times: [NSValue], with maximumSize: CGSize, visibleThumnails: Int) {
        generator = AVAssetImageGenerator(asset: asset)
        generator?.appliesPreferredTrackTransform = true
        
        let scaledSize = CGSize(width: maximumSize.width * UIScreen.main.scale, height: maximumSize.height * UIScreen.main.scale)
        generator?.maximumSize = scaledSize
        var count = 0
        
        let handler: AVAssetImageGeneratorCompletionHandler = { [weak self] (_, cgimage, _, result, error) in
            if let cgimage = cgimage, error == nil && result == AVAssetImageGenerator.Result.succeeded {
                DispatchQueue.main.async(execute: { [weak self] () -> Void in
                    
                    if count == 0 {
                        self?.displayFirstImage(cgimage, visibleThumbnails: visibleThumnails)
                    }
                    self?.displayImage(cgimage, at: count)
                    count += 1
                })
            }
        }
        
        generator?.generateCGImagesAsynchronously(forTimes: times, completionHandler: handler)
    }
    
    private func displayFirstImage(_ cgImage: CGImage, visibleThumbnails: Int) {
        for index in 0...visibleThumbnails {
            displayImage(cgImage, at: index)
        }
    }
    
    private func displayImage(_ cgImage: CGImage, at index: Int) {
        if let imageView = contentView.viewWithTag(index) as? UIImageView {
            let uiimage = UIImage(cgImage: cgImage, scale: 1.0, orientation: UIImage.Orientation.up)
            imageView.image = uiimage
        }
    }
}
