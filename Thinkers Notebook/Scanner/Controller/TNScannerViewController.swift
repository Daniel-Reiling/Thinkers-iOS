//
//  TNScannerViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/31/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import Foundation
import UIKit

class TNScannerViewController: UIViewController {

    // MARK: - Types
    struct Config {
        @UserDefault(GlobalConstants.UserDefaultKeys.autoCaptureEnabled, defaultValue: true)
        static var autoCaptureEnabled: Bool
    }

    enum Orientation {
        case portrait
        case left
        case right
    }

    enum ScannerError: Error {
        case cancelled
        var localizedDescription: String {
            switch self {
            case .cancelled: return "User cancelled scanning."
            }
        }
    }

    // MARK: - UI
    lazy var controlToolbar: UIToolbar = {
        let controlToolbar = UIToolbar()
        controlToolbar.setShadowImage(UIImage(), forToolbarPosition: .any)
        controlToolbar.setBackgroundImage(UIImage(), forToolbarPosition: .any, barMetrics: .default)
        controlToolbar.tintColor = .white
        return controlToolbar
    }()

    lazy var cameraPreview: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        return view
    }()

    lazy var cancelButton: UIButton = {
        let button = UIButton()
        button.setTitle("Cancel", for: .normal)
        return button
    }()

    lazy var scanButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(named: "scan_button"), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        button.addTarget(self, action: #selector(onScan), for: .touchUpInside)
        return button
    }()

    lazy var saveButton: UIButton = {
        let button = UIButton()
        button.setTitle("Save", for: .normal)
        button.addTarget(self, action: #selector(onSave), for: .touchUpInside)
        button.isHidden = true
        return button
    }()

    lazy var scanSummaryButton: ScanSummaryButton = {
        let button = ScanSummaryButton(frame: .zero)
        button.addTarget(self, action: #selector(onScanReview), for: .touchUpInside)
        return button
    }()

    lazy var flashButton: UIBarButtonItem = {
        let button = UIBarButtonItem(image: UIImage(systemName: "bolt.slash.fill"), style: .plain, target: self, action: #selector(onFlashedSwitched))
        return button
    }()

    lazy var autoCaptureButton: UIBarButtonItem = {
        let button = UIBarButtonItem(image: Asset.autoCaptureOn.image, style: .plain, target: self, action: #selector(onAutoManualSwitched))
        let isAutoEnabled = !Config.autoCaptureEnabled
        let newImage = (isAutoEnabled) ? Asset.autoCaptureOn.image : Asset.autoCaptureOff.image
        button.image = newImage
        return button
    }()

    lazy var bottomContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        return view
    }()

    lazy var scanReviewContainer: UIView = {
        let view = UIView()
        view.isHidden = true
        return view
    }()

    lazy var dialogView = DialogView(frame: .zero)

    lazy var hintLabel: PaddedLabel = {
        let label = PaddedLabel()
        return label
    }()

    // MARK: - Private Properties
    private var cameraController: CameraController!
    private var preview: CALayer?
    private var hintController: HintController?
    private var currentOrientation: Orientation = .portrait
    private var isTorchOn = false

    private var scannedImages: [UIImage] = [] {
        didSet {
            saveButton.isHidden = scannedImages.isEmpty
            scanReviewContainer.isHidden = scannedImages.isEmpty
        }
    }

    // MARK: - Public Properties
    var onCompletion: ((Result<ScanResult, Error>) -> Void)?

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        attemptStartScanning()

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceOrientationDidChange),
                                               name: UIDevice.orientationDidChangeNotification, object: nil)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cameraController?.stop()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateUIFor(UIDevice.current.orientation)
        preview?.frame = cameraPreview.bounds
    }

    // MARK: - Private Methods
    private func setupUI() {

        view.backgroundColor = .black
        cameraPreview.backgroundColor = .black
        dialogView.dialogLabel.text = ""

        let infoButton = UIButton()
        infoButton.setImage(UIImage(systemName: "info.circle"), for: .normal)
        infoButton.addTarget(self, action: #selector(showNotebookInfo), for: .touchUpInside)

        let spacer = UIBarButtonItem(barButtonSystemItem: .fixedSpace, target: nil, action: nil)
        spacer.width = 5

        controlToolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(onCancel)),
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            flashButton,
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            autoCaptureButton,
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(image: UIImage(systemName: "info.circle"), style: .plain, target: self, action: #selector(showNotebookInfo))
        ]

        view.addSubview(controlToolbar)
        controlToolbar.addConstraintFromTopSafeArea()
        controlToolbar.addConstraintFromLeft(0, toRight: 0)

        view.addSubview(bottomContainer)
        bottomContainer.addConstraintFromBottomSafeArea()
        bottomContainer.addConstraintHeight(120)
        bottomContainer.addConstraintFromLeft(0, toRight: 0)

        view.addSubview(cameraPreview)
        cameraPreview.addConstraintFromViewBottom(controlToolbar, distance: 0)
        cameraPreview.addConstraintFromLeft(0, toRight: 0)
        cameraPreview.addConstraintFromViewTop(bottomContainer, distance: 0)

        scanReviewContainer.addSubview(scanSummaryButton)
        scanSummaryButton.addConstraintCenteringXY()
        scanSummaryButton.addConstraintHeight(60)
        scanSummaryButton.addConstraintWidth(60)

        let bottomStackView = UIStackView(arrangedSubviews: [scanReviewContainer, scanButton, saveButton])
        bottomStackView.axis = .horizontal
        bottomStackView.distribution = .fillEqually

        bottomContainer.addSubview(bottomStackView)
        bottomStackView.addConstraintFromLeft(16, toRight: 16)
        bottomStackView.addConstraintFromTop(20, toBottom: 20)

        view.addSubview(hintLabel)
        hintLabel.addConstraintFromViewBottom(controlToolbar, distance: 20)
        hintLabel.addConstraintCenteringX()

        // Add DialogView
        var bottomPadding: CGFloat = 0.0
        let bottomUIHeight: CGFloat = 170.0
        if let window = UIApplication.shared.keyWindow {
            bottomPadding = window.safeAreaInsets.bottom
        }

        let initialX = (view.bounds.size.width / 2) - ((view.bounds.size.width - 40) / 2)
        let initialY = self.view.bounds.height - bottomPadding - bottomUIHeight - 70
        self.dialogView.frame = CGRect(x: initialX, y: initialY, width: view.bounds.size.width - 40, height: 50)
        view.addSubview(dialogView)

        hintController = HintController(hintLabel: hintLabel)

        scanSummaryButton.addTarget(self, action: #selector(onScanReview), for: .touchUpInside)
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
            self.onCompletion?(.failure(ScannerError.cancelled))
        }

        alertController.addAction(appSettingsAction)
        alertController.addAction(cancelAction)
        
        DispatchQueue.main.async { [weak self] in
            self?.present(alertController, animated: true, completion: nil)
        }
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
        self.dialogView.center = self.cameraPreview.center

        self.hintLabel.transform = CGAffineTransform(rotationAngle: (.pi / 2))
        self.hintLabel.center = CGPoint(x: (self.view.bounds.width - (hintLabel.bounds.size.height / 2) - 20.0), y: self.view.center.y)
    }

    private func turnIconsLandscapeRight() {
        self.dialogView.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
        self.dialogView.center = self.cameraPreview.center

        self.hintLabel.transform = CGAffineTransform(rotationAngle: (.pi / 2) * -1.0)
        self.hintLabel.center = CGPoint(x: (0.0 + (hintLabel.bounds.size.height / 2) + 20.0), y: self.view.center.y)
    }

    private func turnIconsPortrait() {
        self.dialogView.transform = CGAffineTransform(rotationAngle: 0)
        let aboveBottomUI = CGPoint(x: self.view.center.x,
                                    y: (self.bottomContainer.center.y - self.bottomContainer.bounds.size.height / 2) - 45)
        self.dialogView.center = aboveBottomUI

        self.hintLabel.transform = CGAffineTransform(rotationAngle: 0.0)
        self.hintLabel.center = CGPoint(x: self.view.center.x, y: self.controlToolbar.frame.maxY + (hintLabel.bounds.height / 2) + 20.0)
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
    @objc func onScan() {
        cameraController.resetAutoCaptureCountdown()
        cameraController.captureImage()
    }

    @objc func onScanReview() {
        let storyboard = UIStoryboard(name: "Scanner", bundle: nil)
        guard let reviewNavigationController = storyboard.instantiateViewController(withIdentifier: "ScanReviewNavigationController")
            as? ScanReviewNavigationController else { return }
        guard let reviewViewController = reviewNavigationController.viewControllers.first
            as? ScanReviewViewController else { return }
        reviewViewController.images = scannedImages
        reviewViewController.delegate = self
        reviewNavigationController.modalPresentationStyle = .fullScreen
        present(reviewNavigationController, animated: true, completion: nil)
    }

    @objc func onAutoManualSwitched() {
        let isAutoEnabled = !Config.autoCaptureEnabled
        let newImage = (isAutoEnabled) ? Asset.autoCaptureOn.image : Asset.autoCaptureOff.image

        autoCaptureButton.image = newImage
        Config.autoCaptureEnabled = isAutoEnabled
        cameraController.setAutoScan(isAutoEnabled)

        let hint = (isAutoEnabled) ? "Auto-Scan On" : "Auto-Scan Off"
        hintController?.show(hint: hint, isOn: isAutoEnabled)
    }

    @objc func onFlashedSwitched() {
        isTorchOn.toggle()
        let newImage = (isTorchOn) ? UIImage(systemName: "bolt.fill") : UIImage(systemName: "bolt.slash.fill")
        flashButton.image = newImage
        cameraController.setFlash(isTorchOn)

        let hint = (isTorchOn) ? "Flash On" : "Flash Off"
        hintController?.show(hint: hint, isOn: isTorchOn)
    }

    @objc private func deviceOrientationDidChange(_ notification: Notification) {
        let orientation = UIDevice.current.orientation
        updateUIFor(orientation)
    }

    @objc func showNotebookInfo() {
        let notebookInfoViewController = NotebookInfoViewController().withTransparentNavigationBar
        present(notebookInfoViewController, animated: true, completion: nil)
    }

    @objc func onSave() {
        guard scannedImages.count > 0 else { return }
        let scaledDownImages = scannedImages.map({ImageTools.downsizeLargeImage($0)})
        let scanResult = ScanResult(images: scaledDownImages)
        onCompletion?(.success(scanResult))
    }

    @objc func onCancel(_ sender: Any) {
        if scannedImages.count > 0 {

            let alertController = UIAlertController(title: "Confirm",
                                                    message: "Are you sure you would like to cancel and discard scanned images?",
                                                    preferredStyle: .alert)

            let discardAction = UIAlertAction(title: "Discard", style: .destructive) { [weak self] _ in
                guard let self = self else { return }
                self.onCompletion?(.failure(ScannerError.cancelled))
            }

            let cancelAction = UIAlertAction(title: "Cancel", style: .default, handler: nil)
            alertController.addAction(cancelAction)
            alertController.addAction(discardAction)
            present(alertController, animated: true, completion: nil)
        } else {
            onCompletion?(.failure(ScannerError.cancelled))
        }
    }
}

// MARK: - CameraControllerDelegate
extension TNScannerViewController: CameraControllerDelegate {
    func cameraController(_ controller: CameraController, didProcessScanWithResult image: UIImage) {
        add(scannedImage: image)
        animatePostCapture(ofImage: image)
    }

    func cameraController(_ controller: CameraController, didUpdateUserInstructions instructions: String) {
        DispatchQueue.main.async { [weak self] in
            self?.dialogView.dialogLabel.text = instructions
        }
    }

    func cameraControllerDidError(_ controller: CameraController) {
        Logger.log(level: .info, "Camera Controller did return error.")
    }

    func cameraControllerNeedsOrientation(_ controller: CameraController) -> Orientation {
        return currentOrientation
    }
}

// MARK: - ScanReviewViewControllerDelegate
extension TNScannerViewController: ScanReviewViewControllerDelegate {
    func scanReviewViewController(_ controller: ScanReviewViewController, didFinishWithImages images: [UIImage]) {
        controller.dismiss(animated: true, completion: nil)
        self.scannedImages = images
        scanSummaryButton.update(withImage: scannedImages.first, andCount: scannedImages.count)
    }
}
