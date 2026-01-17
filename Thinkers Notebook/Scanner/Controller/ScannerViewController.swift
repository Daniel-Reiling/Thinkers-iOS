//
//  ScannerViewController.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/17/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import UIKit

public class ScannerViewController: UIViewController {

    enum ScannerError: Error {

        case cancelled

        var localizedDescription: String {
            switch self {
            case .cancelled: return "User cancelled scanning."
            }
        }
    }
    
    // MARK: - IBOutlets
    @IBOutlet weak var cameraPreview: UIView!
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet weak var scanButton: UIButton!
    @IBOutlet weak var bottomUIContainer: UIView!
    @IBOutlet weak var flashButton: UIButton!
    @IBOutlet weak var autoCaptureButton: UIButton!
    @IBOutlet weak var saveButton: ScannerSaveButton!
    @IBOutlet weak var scanSummaryButton: ScanSummaryButton!
    @IBOutlet weak var hintLabel: UILabel!
    @IBOutlet weak var scannerToolbar: ScannerToolbar!

    // MARK: - Types
    struct Config {
        @UserDefault("auto_capture_enabled", defaultValue: true)
        static var autoCaptureEnabled: Bool
    }

    enum Orientation {
        case portrait
        case left
        case right
    }

    // MARK: - Public Properties
    public weak var delegate: ScannerViewControllerDelegate?
    var onCompletion: ((Result<ScanResult, Error>) -> Void)?

    // MARK: - Private Properties
    private var cameraController: CameraController!
    private var preview: CALayer?
    private var isTorchOn = false
    private var dialogView: DialogView = {
        let view = DialogView(frame: CGRect.zero)
        return view
    }()
    private var hintController: HintController?
    private let imageBundle = Bundle(for: ScannerViewController.self)
    private var currentOrientation: Orientation = .portrait
    private var scannedImages: [UIImage] = []

    // MARK: - UIViewController
    override public func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
    }

    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceOrientationDidChange),
                                               name: UIDevice.orientationDidChangeNotification, object: nil)

        attemptStartScanning()
    }

    override public func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cameraController.stop()
    }

    override public func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateUIFor(UIDevice.current.orientation)
        preview?.frame = cameraPreview.bounds
    }

    // MARK: - Initialization
    public static func makeScannerViewController() -> ScannerViewController? {
        
        let scannerStoryboard = UIStoryboard(name: "Scanner", bundle: Bundle(for: ScannerViewController.self))
        guard let scannerViewController = scannerStoryboard
            .instantiateInitialViewController() as? ScannerViewController else { return nil }

        // Configure vc
        scannerViewController.modalPresentationStyle = .fullScreen

        return scannerViewController
    }

    // MARK: - Private Methods
    private func setupUI() {

        view.backgroundColor = .black
        cameraPreview.backgroundColor = .black
        dialogView.dialogLabel.text = ""

        // Set scan button image
        let scanButtonImage = UIImage(named: "scan_button", in: imageBundle, compatibleWith: nil)
        scanButton.setImage(scanButtonImage, for: .normal)
        scanButton.imageView?.contentMode = .scaleAspectFit

        let flashButtonImage = (isTorchOn) ?
            UIImage(named: "flash_on_icon", in: imageBundle, compatibleWith: nil) :
            UIImage(named: "flash_off_icon", in: imageBundle, compatibleWith: nil)
        flashButton.setImage(flashButtonImage, for: .normal)

        let autoCaptureButtonImage = (Config.autoCaptureEnabled) ?
            UIImage(named: "auto_shutter_icon", in: imageBundle, compatibleWith: nil) :
            UIImage(named: "manual_shutter_icon", in: imageBundle, compatibleWith: nil)
        autoCaptureButton.setImage(autoCaptureButtonImage, for: .normal)

        cancelButton.addTarget(self, action: #selector(onCancel(_:)), for: .touchUpInside)
        flashButton.addTarget(self, action: #selector(onFlashedSwitched), for: .touchUpInside)
        autoCaptureButton.addTarget(self, action: #selector(onAutoManualSwitched), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(onSave), for: .touchUpInside)
        scanSummaryButton.addTarget(self, action: #selector(onScanReview), for: .touchUpInside)

        // Add DialogView
        var bottomPadding: CGFloat = 0.0
        let bottomUIHeight: CGFloat = 120.0
        if let window = UIApplication.shared.keyWindow {
            bottomPadding = window.safeAreaInsets.bottom
        }

        let initialX = (view.bounds.size.width / 2) - ((view.bounds.size.width - 40) / 2)
        let initialY = self.view.bounds.height - bottomPadding - bottomUIHeight - 70
        self.dialogView.frame = CGRect(x: initialX, y: initialY, width: view.bounds.size.width - 40, height: 50)
        view.addSubview(dialogView)

        // Setup hintLabel
        hintController = HintController(hintLabel: hintLabel)
    }

    private func setupCameraController() {
        cameraController = CameraController()
        cameraController.delegate = self
        cameraController.setAutoScan(Config.autoCaptureEnabled)
    }

    private func attemptStartScanning() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: // The user has previously granted access to the camera.
            setupCameraController()
            startScanning()
        case .notDetermined: // The user has not yet been asked for camera access.
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    DispatchQueue.main.async { [weak self] in
                        self?.setupCameraController()
                        self?.startScanning()
                        self?.resetPreview()
                    }
                } else {
                    self?.showNoCameraPermissionWarning()
                }
            }
        case .denied, .restricted: // The user has previously denied access.
            showNoCameraPermissionWarning()
        @unknown default:
            showNoCameraPermissionWarning()
        }
    }

    private func showNoCameraPermissionWarning() {
        let alertController = UIAlertController(title: "Permission Denied",
                                                message: "Please visit app settings to grant this app permission to the camera.",
                                                preferredStyle: .alert)

        let appSettingsAction = UIAlertAction(title: "Settings", style: .default) { _ in
            UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
        }

        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { [weak self] _ in
            guard let self = self else { return }
            self.delegate?.scannerViewControllerDidCancel(self)
            self.onCompletion?(.failure(ScannerError.cancelled))
        }

        alertController.addAction(appSettingsAction)
        alertController.addAction(cancelAction)
        present(alertController, animated: true, completion: nil)
    }

    private func startScanning() {

        preview?.removeFromSuperlayer()
        cameraController.stop()

        guard cameraController.start() == true else {
            print("Could not start device")
            return
        }

        preview = cameraController.previewLayer
        cameraPreview.layer.addSublayer(preview!)
        preview!.frame = cameraPreview.bounds
    }

    private func resetPreview() {
        preview?.removeFromSuperlayer()
        preview = nil
        preview = cameraController.previewLayer
        cameraPreview.layer.addSublayer(preview!)
        preview!.frame = cameraPreview.bounds
    }

    private func updateUIFor(_ orientation: UIDeviceOrientation, isInitial: Bool = false) {
        if orientation.rawValue == 3 {
            turnIconsLandscapeLeft()
            currentOrientation = .left
        } else if orientation.rawValue == 4 {
            turnIconsLandscapeRight()
            currentOrientation = .right
        } else if orientation.rawValue == 1 {
            turnIconsPortrait()
            currentOrientation = .portrait
        } else if isInitial {
            turnIconsPortrait()
            currentOrientation = .portrait
        }
    }

    private func turnIconsLandscapeLeft() {
        self.dialogView.transform = CGAffineTransform(rotationAngle: (.pi / 2))
        self.dialogView.center = self.view.center

        self.hintLabel.transform = CGAffineTransform(rotationAngle: (.pi / 2))
        self.hintLabel.center = CGPoint(x: (self.view.bounds.width - (hintLabel.bounds.size.height / 2) - 20.0), y: self.view.center.y)

        UIView.animate(withDuration: 0.3) {
            self.cancelButton.transform = CGAffineTransform(rotationAngle: (.pi / 2))
            self.flashButton.transform = CGAffineTransform(rotationAngle: (.pi / 2))
            self.autoCaptureButton.transform = CGAffineTransform(rotationAngle: (.pi / 2))
            self.scanButton.transform = CGAffineTransform(rotationAngle: (.pi / 2))
            self.saveButton.transform = CGAffineTransform(rotationAngle: (.pi / 2))
            self.scanSummaryButton.transform = CGAffineTransform(rotationAngle: (.pi / 2))
        }
    }

    private func turnIconsLandscapeRight() {
        self.dialogView.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
        self.dialogView.center = self.view.center

        self.hintLabel.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
        self.hintLabel.center = CGPoint(x: (0.0 + (hintLabel.bounds.size.height / 2) + 20.0), y: self.view.center.y)

        UIView.animate(withDuration: 0.3) {
            self.cancelButton.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
            self.flashButton.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
            self.autoCaptureButton.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
            self.scanButton.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
            self.saveButton.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
            self.scanSummaryButton.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
        }
    }

    private func turnIconsPortrait() {
        self.dialogView.transform = CGAffineTransform(rotationAngle: 0)
        let aboveBottomUI = CGPoint(x: self.view.center.x,
                                    y: (self.bottomUIContainer.center.y - self.bottomUIContainer.bounds.size.height / 2) - 45)
        self.dialogView.center = aboveBottomUI

        self.hintLabel.transform = CGAffineTransform(rotationAngle: 0.0)
        self.hintLabel.center = CGPoint(x: self.view.center.x, y: self.scannerToolbar.frame.maxY + (hintLabel.bounds.height / 2) + 20.0)

        UIView.animate(withDuration: 0.3) {
            self.cancelButton.transform = CGAffineTransform(rotationAngle: 0.0)
            self.flashButton.transform = CGAffineTransform(rotationAngle: 0.0)
            self.autoCaptureButton.transform = CGAffineTransform(rotationAngle: 0.0)
            self.scanButton.transform = CGAffineTransform(rotationAngle: 0.0)
            self.saveButton.transform = CGAffineTransform(rotationAngle: 0.0)
            self.scanSummaryButton.transform = CGAffineTransform(rotationAngle: 0.0)
        }
    }

    private func add(scannedImage image: UIImage) {
        scannedImages.append(image)
        scanSummaryButton.update(withImage: image, andCount: scannedImages.count)
    }

    private func animatePostCapture(ofImage image: UIImage) {
        var correctedImage = image

        // GET CURRENT ORIENTATION
        if currentOrientation == .left {
            correctedImage = correctedImage.rotate(radians: (.pi / 2))!
        } else if currentOrientation == .right {
            correctedImage = correctedImage.rotate(radians: (.pi / 2) * -1)!
        }

        let imageFrame = cameraPreview.frame.insetBy(dx: 20.0, dy: 20.0)

        let imageView = UIImageView(frame: imageFrame)
        imageView.contentMode = .scaleAspectFit
        imageView.image = correctedImage

        view.addSubview(imageView)

        imageView.alpha = 0.0

        // GET BUTTON FRAME
        guard let buttonFrame = scanSummaryButton.superview?.convert(scanSummaryButton.frame, to: view) else { return }

        imageView.fadeIn { _ in
            imageView.animate(1.0, delay: 1.0, animations: {
                imageView.frame = buttonFrame
                imageView.alpha = 0.0
            }, completion: {
                imageView.removeFromSuperview()
            })
        }
    }

    // MARK: - Handlers
    @objc private func deviceOrientationDidChange(_ notification: Notification) {
        let orientation = UIDevice.current.orientation
        updateUIFor(orientation)
    }

    @objc func onSave() {
        guard scannedImages.count > 0 else { return }
        let scaledDownImages = scannedImages.map({ImageTools.downsizeLargeImage($0)})
        let scanResult = ScanResult(images: scaledDownImages)
        delegate?.scannerViewController(self, didFinishWith: scanResult)
        onCompletion?(.success(scanResult))
    }

    @objc func onCancel(_ sender: Any) {

        if scannedImages.count > 0 {

            let alertController = UIAlertController(title: "Confirm",
                                                    message: "Are you sure you would like to cancel and discard scanned images?",
                                                    preferredStyle: .alert)

            let discardAction = UIAlertAction(title: "Discard", style: .destructive) { [weak self] _ in
                guard let self = self else { return }
                self.delegate?.scannerViewControllerDidCancel(self)
                self.onCompletion?(.failure(ScannerError.cancelled))
            }

            let cancelAction = UIAlertAction(title: "Cancel", style: .default, handler: nil)
            alertController.addAction(cancelAction)
            alertController.addAction(discardAction)
            present(alertController, animated: true, completion: nil)
        } else {
            self.delegate?.scannerViewControllerDidCancel(self)
            onCompletion?(.failure(ScannerError.cancelled))
        }
    }

    @objc func onFlashedSwitched() {
        isTorchOn.toggle()
        let newImage = (isTorchOn) ?
            UIImage(named: "flash_on_icon", in: imageBundle, compatibleWith: nil) :
            UIImage(named: "flash_off_icon", in: imageBundle, compatibleWith: nil)
        flashButton.setImage(newImage, for: .normal)
        cameraController.setFlash(isTorchOn)

        let hint = (isTorchOn) ? "Flash On" : "Flash Off"
        hintController?.show(hint: hint, isOn: isTorchOn)
    }

    @objc func onAutoManualSwitched() {
        let isAutoEnabled = !Config.autoCaptureEnabled
        let newImage = (isAutoEnabled) ?
            UIImage(named: "auto_shutter_icon", in: imageBundle, compatibleWith: nil) :
            UIImage(named: "manual_shutter_icon", in: imageBundle, compatibleWith: nil)
        autoCaptureButton.setImage(newImage, for: .normal)
        Config.autoCaptureEnabled = isAutoEnabled
        cameraController.setAutoScan(isAutoEnabled)

        let hint = (isAutoEnabled) ? "Auto-Scan On" : "Auto-Scan Off"
        hintController?.show(hint: hint, isOn: isAutoEnabled)
    }

    @objc func onScanReview() {
        guard let reviewNavigationController = storyboard?.instantiateViewController(withIdentifier: "ScanReviewNavigationController")
            as? ScanReviewNavigationController else { return }
        guard let reviewViewController = reviewNavigationController.viewControllers.first
            as? ScanReviewViewController else { return }

        reviewViewController.images = scannedImages
        reviewViewController.delegate = self
        reviewNavigationController.modalPresentationStyle = .fullScreen

        present(reviewNavigationController, animated: true, completion: nil)
    }

    // MARK: - IBActions
    @IBAction func onScan(_ sender: Any) {
        cameraController.captureImage()
    }
}

// MARK: - CameraControllerDelegate
extension ScannerViewController: CameraControllerDelegate {

    func cameraController(_ controller: CameraController, didProcessScanWithResult image: UIImage) {
        add(scannedImage: image)
        animatePostCapture(ofImage: image)
    }

    func cameraController(_ controller: CameraController, didUpdateUserInstructions instructions: String) {
        dialogView.dialogLabel.text = instructions
    }

    func cameraController(_ controller: CameraController, didUpdateEstimatedOrientaiton orientation: CameraController.EstimatedOrientation) {
    }

    func cameraControllerNeedsOrientation(_ controller: CameraController) -> TNScannerViewController.Orientation {
        return .portrait
    }

    func cameraControllerDidError(_ controller: CameraController) {
        print("Errored out")
    }
}

// MARK: - ScanReviewViewControllerDelegate
extension ScannerViewController: ScanReviewViewControllerDelegate {
    func scanReviewViewController(_ controller: ScanReviewViewController, didFinishWithImages images: [UIImage]) {
        controller.dismiss(animated: true, completion: nil)

        self.scannedImages = images
        scanSummaryButton.update(withImage: scannedImages.first, andCount: scannedImages.count)
    }
}
