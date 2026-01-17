//
//  CameraController.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/18/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import Foundation
import UIKit

class CameraController: NSObject {
    
    enum Config {
        static let minimumWidthPercentForCapture: CGFloat = 0.6
        static let maximumWidthPercentForCapture: CGFloat = 0.85
        static let hiddenPreviewHeight: CGFloat = 120.0

        @UserDefault("auto_capture_enabled", defaultValue: true)
        static var autoCaptureEnabled: Bool
    }

    enum UserInstruction {
        static let positionDocumentInView = "Position entire document in view"
        static let lookAtDocument = "Move document in view"
        static let moveCloser = "Move closer"
        static let tooClose = "Too close"
        static let holdSteady = "Hold steady"
        static let readyForCapture = "Ready for capture"
    }

    enum EstimatedOrientation {
        case landscape
        case portrait
        case unknown
    }

    // MARK: - Public Properties
    var previewLayer: AVCaptureVideoPreviewLayer?
    weak var delegate: CameraControllerDelegate?

    // MARK: - Private Properties
    private var isScanning = false
    private var captureDevice: AVCaptureDevice?
    private var session: AVCaptureSession?
    private var videoDataOutput: AVCaptureVideoDataOutput?
    private var bufferSize: CGSize = .zero
    private var photoOutput: AVCapturePhotoOutput?
    private var featureOutlineLayer: CAShapeLayer?
    private var rectResultsFilter = RectangleResultsFilter()
    private var visionDetector: VisionRectangleDetector?
    private var autoCaptureController = AutoCaptureController()
    private var outputQueue = DispatchQueue(label: "AVMetaDataOutputQueue",
                                            qos: .userInitiated,
                                            attributes: .concurrent,
                                            autoreleaseFrequency: .workItem,
                                            target: nil)
    private var frameProcessingQueue = DispatchQueue(label: "FrameProcessingQueue",
                                                     qos: .userInitiated,
                                                     attributes: .concurrent,
                                                     autoreleaseFrequency: .workItem,
                                                     target: nil)

    private var topPadding: CGFloat = 0.0
    private var bottomPadding: CGFloat = 0.0
    private var windowSize: CGSize?
    private var visibleRect: CGRect? {
        guard let preview = previewLayer else {
            return nil
        }

        return preview.bounds
    }

    private var estimatedOrientation: EstimatedOrientation = .unknown

    // Sample buffer used to serialize vision request processing on frames
    private var currentBuffer: CVImageBuffer?

    // Queue for dispatching vision retangle detection requests
    private var visionQueue = DispatchQueue(label: "com.thinkers.visionprocessingqueue")

    // MARK: - Initializers
    override init() {
        super.init()

        DispatchQueue.main.async {
            if let window = UIApplication.shared.keyWindow {
                self.topPadding = window.safeAreaInsets.top
                self.bottomPadding = window.safeAreaInsets.bottom
                self.windowSize = window.bounds.size
            }
        }

        self.visionDetector = VisionRectangleDetector(completion: self.handleRectangleResult)
        self.autoCaptureController.delegate = self
    }

    // MARK: - Public Methods
    func start() -> Bool {
        
        // Create the capture session
        guard let newSession = makeCaptureSession() else {
            self.delegate?.cameraControllerDidError(self)
            return false
        }

        session = newSession

        session?.beginConfiguration()

        // Configure the video preview
        let newPreview = AVCaptureVideoPreviewLayer(session: session!)
        newPreview.videoGravity = .resizeAspectFill
        previewLayer = newPreview

        // Add outline layer to visualize the rectangle in the live feed
        let newOutline = makeFeatureOutlineLayer()
        featureOutlineLayer = newOutline
        newOutline.frame = newPreview.bounds
        newPreview.addSublayer(newOutline)

        // configure outputs for session
        guard addVideoMetadataOutput(to: session!) else {
            self.delegate?.cameraControllerDidError(self)
            return false
        }

        guard addPhotoMetadataOutput(to: session!) else {
            self.delegate?.cameraControllerDidError(self)
            return false
        }

        session?.commitConfiguration()

        session?.startRunning()

        isScanning = true
        return true
    }

    func stop() {
        isScanning = false
        session?.stopRunning()
        session = nil
        previewLayer = nil
        featureOutlineLayer = nil
    }

    func setFlash(_ value: Bool) {
        guard let device = captureDevice, device.hasTorch == true else {
            print("Flash not suppported on device")
            return
        }

        do {
            try device.lockForConfiguration()
            device.torchMode = (value) ? .on : .off
            device.unlockForConfiguration()
        } catch {
            print(error)
        }
    }

    func setAutoScan(_ value: Bool) {
        self.autoCaptureController.autoCaptureEnabled = value
    }

    func captureImage() {
        guard isScanning else { return }
        guard let photoOutput = self.photoOutput else {
            print("ERROR: could not take photo due to no photo outout")
            return
        }

        photoOutput.connection(with: .video)?.videoOrientation = .landscapeRight

        let photoSettings = AVCapturePhotoSettings()
        photoSettings.flashMode = .off
        photoSettings.isHighResolutionPhotoEnabled = true
        photoOutput.capturePhoto(with: photoSettings, delegate: self)

        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }

    func resetAutoCaptureCountdown() {
        autoCaptureController.resetCountdown()
    }

    // MARK: - Private Methods
    private func makeCaptureSession() -> AVCaptureSession? {
        guard let videoCamera = getCaptrueDevice() else { return nil }

        self.captureDevice = videoCamera

        let videoInput: AVCaptureInput
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCamera)
        } catch {
            return nil
        }

        // Create capture session
        let session = AVCaptureSession()
        session.sessionPreset = .high

        // Add video input to session
        if !session.canAddInput(videoInput) {
            return nil
        }
        session.addInput(videoInput)

        session.commitConfiguration()
        return session
    }

    private func getCaptrueDevice() -> AVCaptureDevice? {
        
        if let device = AVCaptureDevice.default(.builtInTripleCamera, for: .video, position: .back) {
            return device
        }

        if let device = AVCaptureDevice.default(.builtInDualCamera, for: .video, position: .back) {
            return device
        }

        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) {
            return device
        }

        return AVCaptureDevice.default(for: .video)
    }

    private func addVideoMetadataOutput(to session: AVCaptureSession) -> Bool {

        let videoOutput = AVCaptureVideoDataOutput()

        guard session.canAddOutput(videoOutput) else { return false }

        let captureConnection = videoOutput.connection(with: .video)
        captureConnection?.isEnabled = true
        captureConnection?.videoOrientation = .landscapeRight

        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(self, queue: outputQueue)

        do {
            try captureDevice!.lockForConfiguration()
            let dimensions = CMVideoFormatDescriptionGetDimensions((captureDevice?.activeFormat.formatDescription)!)
            bufferSize.width = CGFloat(dimensions.width)
            bufferSize.height = CGFloat(dimensions.height)
            captureDevice!.unlockForConfiguration()
        } catch {
            Logger.log(level: .error, "\(error)")
        }

        // Configure video output
        session.addOutput(videoOutput)

        return true
    }

    private func addPhotoMetadataOutput(to session: AVCaptureSession) -> Bool {
        let newPhotoOutput = AVCapturePhotoOutput()
        newPhotoOutput.isHighResolutionCaptureEnabled = true
        newPhotoOutput.isLivePhotoCaptureEnabled = false

        guard session.canAddOutput(newPhotoOutput) else {
            return false
        }

        session.addOutput(newPhotoOutput)
        self.photoOutput = newPhotoOutput

        return true
    }

    private func makeFeatureOutlineLayer() -> CAShapeLayer {
        let shapeLayer = CAShapeLayer()
        shapeLayer.strokeColor = UIColor.green.cgColor
        shapeLayer.lineWidth = 5.0
        shapeLayer.fillColor = UIColor.white.withAlphaComponent(0.5).cgColor
        return shapeLayer
    }

    private lazy var handleRectangleResult: (TNRectangle?) -> Void = { [weak self] result in

        guard let self = self else { return }
        guard self.isScanning else { return }

        let filteredRect = self.rectResultsFilter.filter(withRect: result)

        guard let rect = filteredRect else {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.featureOutlineLayer?.path = nil
            }
            return
        }

        let topLeft = self.convert(rect.topLeft)
        let topRight = self.convert(rect.topRight)
        let bottomLeft = self.convert(rect.bottomLeft)
        let bottomRight = self.convert(rect.bottomRight)

        let path = UIBezierPath()
        path.move(to: topLeft)
        path.addLine(to: topRight)
        path.addLine(to: bottomRight)
        path.addLine(to: bottomLeft)
        path.close()

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.featureOutlineLayer?.path = path.cgPath
        }
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension CameraController: AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {

        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            Logger.log(level: .error, "ERROR: Could not get image buffer from samplebuffer.")
            return
        }

        if currentBuffer == nil {
            currentBuffer = imageBuffer
            runVisionRetangleDetectionOnCurrentFrame()
        } else {
            Logger.log(level: .debug, "Skipping frame due to vision still processing previous frame.")
        }

        frameProcessingQueue.async { [weak self] in
            self?.determineInstructionsToDisplay()
        }
    }

    private func runVisionRetangleDetectionOnCurrentFrame() {
        visionQueue.async { [weak self] in
            guard let self = self else { return }
            defer { self.currentBuffer = nil }
            let ciImage = CIImage(cvImageBuffer: self.currentBuffer!)
            self.visionDetector?.getRectangle(forImage: ciImage)
        }
    }

    private func convert(_ point: CGPoint) -> CGPoint {

        guard let preview = previewLayer else {
            return point
        }

        // Need to convert points from CoreImage coordinate space to the preview layer coordinate space.
        // 1 - Flip x and y to account from differing coordinate
        // 2 - Scale the incoming normalized values to the preview layer size
        let invertedPoint = CGPoint(x: point.x, y: (1.0 - point.y))
        let convertedPoint = preview.layerPointConverted(fromCaptureDevicePoint: invertedPoint)
        return convertedPoint
    }

    private func determineInstructionsToDisplay() {
        guard previewLayer != nil else {
            return
        }

        guard let rect = rectResultsFilter.getAverageRect() else {
            // No average rect means there is no rect being displayed to the user
            autoCaptureController.stopAutoCaptureTimer()
            updateUserInstructions(UserInstruction.lookAtDocument)
            return
        }

        let convertedBoundingBox = convert(rect.boundingBox)

        let boxWidth = convertedBoundingBox.size.width
        let boxHeight = convertedBoundingBox.size.height

        if boxWidth > boxHeight {
            estimatedOrientation = .portrait
        } else {
            estimatedOrientation = .landscape
        }

        guard let visibleRect = self.visibleRect else {
            autoCaptureController.stopAutoCaptureTimer()
            return
        }

        guard visibleRect.contains(convertedBoundingBox) else {
            autoCaptureController.stopAutoCaptureTimer()
            updateUserInstructions(UserInstruction.positionDocumentInView)
            return
        }

        var fillPercentage: CGFloat = 0.0
        if boxWidth > boxHeight {
            fillPercentage = boxWidth / visibleRect.size.width
        } else {
            fillPercentage = boxHeight / visibleRect.size.height
        }

        if fillPercentage > Config.minimumWidthPercentForCapture && fillPercentage < Config.maximumWidthPercentForCapture {
            if Config.autoCaptureEnabled {
                autoCaptureController.startAutoCaptureTimer()
                if let timeRemaining = autoCaptureController.getCountdownValue() {
                    updateUserInstructions("\(UserInstruction.holdSteady).. \(timeRemaining)")
                } else {
                    updateUserInstructions(UserInstruction.holdSteady)
                }
            } else {
                autoCaptureController.stopAutoCaptureTimer()
                updateUserInstructions(UserInstruction.readyForCapture)
            }
        } else if fillPercentage <= Config.minimumWidthPercentForCapture {
            autoCaptureController.stopAutoCaptureTimer()
            updateUserInstructions(UserInstruction.moveCloser)
        } else if fillPercentage > Config.maximumWidthPercentForCapture {
            autoCaptureController.stopAutoCaptureTimer()
            updateUserInstructions(UserInstruction.tooClose)
        }
    }

    private func convert(_ rect: CGRect) -> CGRect {
        let boundingBox = CGRect(x: rect.origin.x, y: (1.0 - rect.origin.y - rect.size.height), width: rect.size.width, height: rect.size.height)
        let scaledBox = previewLayer!.layerRectConverted(fromMetadataOutputRect: boundingBox)

        return scaledBox
    }

    private func updateUserInstructions(_ instruction: String) {
        DispatchQueue.main.async {
            self.delegate?.cameraController(self, didUpdateUserInstructions: instruction)
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraController: AVCapturePhotoCaptureDelegate {

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {

        if let error = error {
            Logger.log(level: .error, "Could not capture image: \(error.localizedDescription)")
            return
        }

        guard let imageData = photo.fileDataRepresentation() else { return }
        guard let image = UIImage(data: imageData) else { return }

        let averageRect = rectResultsFilter.getAverageRect()
        let orientation = delegate?.cameraControllerNeedsOrientation(self) ?? .portrait

        print("🚨 captured orientation: \(orientation)")

        guard let processedImage = ImageProcessor().process(image: image, rect: averageRect, orientation: orientation) else { return }

        self.delegate?.cameraController(self, didProcessScanWithResult: processedImage)
    }
}

// MARK: - AutoCaptureControllerDelegate
extension CameraController: AutoCaptureControllerDelegate {
    func autoCaptureControllerDidSignalAutoCapture(_ controller: AutoCaptureController) {
        captureImage()
    }
}
