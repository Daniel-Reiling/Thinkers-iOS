//
//  AudioCaptureViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

typealias AudioCaptureCompleton = (Result<(URL, String?), Error>) -> Void

class AudioCaptureViewController: UIViewController {

    // MARK: - Types
    enum AudioRecodingState {
        case ready
        case recording
        case recorded
        case playing
        case paused
        
        var audioVisualizationMode: AudioVisualizationView.AudioVisualizationMode {
            switch self {
            case .ready, .recording:
                return .write
            case .paused, .playing, .recorded:
                return .read
            }
        }
    }

    // MARK: - UI
    private let noteNameTextField: UITextField = {
        let textField = UITextField()
        textField.font = UIFont.preferredFont(for: .title1, weight: .semibold)
        textField.textColor = .label
        textField.placeholder = "Example" 
        return textField
    }()

    // MARK: - Public Properties
    var captureAudioInternalCompletion: AudioCaptureCompleton?

    // MARK: - Private Properties
    private var recordButton: RecordButton?
    private let playButton = UIButton(type: .custom)
    private let timeLabel = UILabel()
    private let goBackwardButton = UIButton(type: .custom)
    private let goForwardButton = UIButton(type: .custom)

    private let audioVisualizationView = AudioVisualizationView()
    private let viewModel = AudioCaptureViewModel()
    private var chronometer: Chronometer?

    // MARK: - Deinit
    deinit {
        chronometer?.stop()
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupNavigationBar()
        setupViewModel()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        recordButton?.frame = CGRect(x: view.bounds.width / 2 - 30,
                                     y: view.bounds.height - view.safeAreaInsets.bottom - 60 - 8,
                                     width: 60,
                                     height: 60)
    }

    // MARK: - Private Properties
    private func setupView() {
        view.backgroundColor = .systemBackground

        audioVisualizationView.backgroundColor = .clear
        view.addSubview(audioVisualizationView)
        audioVisualizationView.addConstraint(fromLeft: 0, toRight: 0)
        audioVisualizationView.addConstraintHeight(200)
        audioVisualizationView.addConstraintFromTopSafeArea(constant: 171)
        audioVisualizationView.audioCurrentTimeUpdate = { [weak self] duration in
            self?.updateTimerLabel(with: duration)
        }
        
        let overlay = UIView()
        overlay.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.6)
        audioVisualizationView.addSubview(overlay)
        overlay.addConstraint(fromLeft: 0, toRight: 0)
        overlay.addConstraintFromBottom(0)
        overlay.addConstraintHeight(100)
        
        timeLabel.font = UIFont.systemFont(ofSize: 35, weight: .bold)
        timeLabel.textColor = Asset.controlColor.color
        timeLabel.textAlignment = .center
        view.addSubview(timeLabel)
        timeLabel.addConstraintWidth(200)
        timeLabel.addConstraintCenteringX()
        timeLabel.addConstraintFromViewBottom(audioVisualizationView, distance: 40)
        timeLabel.text = "00:00"
        
        let recordButton = RecordButton(frame: CGRect(x: 0, y: 0, width: 60, height: 60))
        view.addSubview(recordButton)
        recordButton.addConstraintFromBottomSafeArea(constant: 8)
        recordButton.addConstraintWidth(60, height: 60)
        recordButton.delegate = self
        self.recordButton = recordButton
        
        let config = UIImage.SymbolConfiguration(pointSize: 36)
        playButton.setImage(.playFill, for: .normal, configuration: config)
        playButton.setImage(.pauseFill, for: .selected, configuration: config)
        playButton.contentMode = .scaleAspectFill
        playButton.tintColor = Asset.controlColor.color
        view.addSubview(playButton)
        playButton.addConstraintWidth(36, height: 36)
        playButton.addConstraintFromViewBottom(timeLabel, distance: 20)
        playButton.addConstraintCenteringX()
        playButton.isHidden = true
        playButton.add(for: .touchUpInside) { [weak self, weak playButton] in
            guard let self = self, let playButton = playButton else { return }
            
            playButton.isSelected.toggle()
            
            switch self.currentState {
            case .recording:
                return
            case .recorded, .paused:
                do {
                    let duration = try self.viewModel.startPlaying()
                    self.currentState = .playing
                    self.audioVisualizationView.meteringLevels = self.viewModel.currentAudioRecord!.meteringLevels
                    self.audioVisualizationView.play(for: duration)
                } catch {
                    self.showAlert(with: error)
                }
            case .playing:
                do {
                    try self.viewModel.pausePlaying()
                    self.currentState = .paused
                    self.audioVisualizationView.pause()
                } catch {
                    self.showAlert(with: error)
                }
            default:
                break
            }
        }
        
        let config1 = UIImage.SymbolConfiguration(pointSize: 24)

        goBackwardButton.setPreferredSymbolConfiguration(config1, forImageIn: .normal)
        goForwardButton.setPreferredSymbolConfiguration(config1, forImageIn: .normal)
        goBackwardButton.isHidden = true
        goForwardButton.isHidden = true
        
        goBackwardButton.setImage(.gobackward15, for: .normal)
        goBackwardButton.tintColor = Asset.controlColor.color
        goForwardButton.setImage(.goforward15, for: .normal)
        goForwardButton.tintColor = Asset.controlColor.color
        
        view.addSubview(goBackwardButton)
        view.addSubview(goForwardButton)
        
        goForwardButton.addConstraintFromViewRight(playButton, distance: 28)
        goBackwardButton.addConstraintFromViewLeft(playButton, distance: 28)
        goForwardButton.addConstraintCenteringY(playButton, offset: 0)
        goBackwardButton.addConstraintCenteringY(playButton, offset: 0)
        
        goForwardButton.add(for: .touchUpInside) { [weak self] in
            guard let info = try? self?.viewModel.goForward() else { return }
            self?.audioVisualizationView.info = info
        }
        goBackwardButton.add(for: .touchUpInside) { [weak self] in
            guard let info = try? self?.viewModel.goBackward() else { return }
            self?.audioVisualizationView.info = info
        }
    }
    
    private func setupViewModel() {
        viewModel.askAudioRecordingPermission()
        
        viewModel.audioMeteringLevelUpdate = { [weak self] meteringLevel in
            guard let self = self, self.audioVisualizationView.audioVisualizationMode == .write else {
                return
            }
            self.audioVisualizationView.add(meteringLevel: meteringLevel)
        }
        
        viewModel.currentTimeDidUpdate = { [weak self] time in
            self?.updateTimerLabel(with: time)
        }
        
        viewModel.audioDidFinish = { [weak self] in
            self?.currentState = .recorded
            self?.playButton.isSelected = false
            self?.audioVisualizationView.stop()
        }
    }
    
    private func updateTimerLabel(with time: Double) {
        let minutes = Int(time) / 60 % 60
        let seconds = Int(time) % 60
        timeLabel.text = String(format: "%02i:%02i", minutes, seconds)
    }
    
    private func setupNavigationBar() {
        title = "New Audio Note"
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(didSelectCancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(didSelectDone))
        navigationItem.rightBarButtonItem?.isEnabled = false
    }
    
    @objc private func didSelectCancel(sender: UIBarButtonItem) {
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func didSelectDone(sender: UIBarButtonItem) {
        guard let url = viewModel.currentAudioRecord?.audioFilePathLocal else { return }
        let name = noteNameTextField.text
        captureAudioInternalCompletion?(.success((url, name)))
        dismiss(animated: true, completion: nil)
    }
    
    private var currentState: AudioRecodingState = .ready {
        didSet {
            audioVisualizationView.audioVisualizationMode = self.currentState.audioVisualizationMode
            let inPlayMode = [.recorded, .paused, .playing].contains(currentState)
            playButton.isHidden = !inPlayMode
            goBackwardButton.isHidden = !inPlayMode
            goForwardButton.isHidden = !inPlayMode
            navigationItem.rightBarButtonItem?.isEnabled = currentState == .recorded
        }
    }
    
    // MARK: - Actions
    
    func captureAudioFromController(_ controller: UIViewController,
                                    with completion: AudioCaptureCompleton?) {
        
        captureAudioInternalCompletion = completion
        controller.present(self.withTransparentNavigationBar, animated: true, completion: nil)
    }
    
    @IBAction private func clearButtonTapped(_ sender: AnyObject) {
        do {
            try self.viewModel.resetRecording()
            self.audioVisualizationView.reset()
            self.currentState = .ready
        } catch {
            self.showAlert(with: error)
        }
    }
}

// MARK: - RecordButtonDelegate
extension AudioCaptureViewController: RecordButtonDelegate {
    
    func tapButton(isRecording: Bool) {
        if isRecording {
            if currentState == .ready {
                startRecording()
            }
            
            if currentState == .recorded {
                displayAlertForRerecording()
            }
        } else {
            chronometer?.stop()
            chronometer = nil
            
            viewModel.currentAudioRecord?.meteringLevels = self.audioVisualizationView.scaleSoundDataToFitScreen()
            audioVisualizationView.audioVisualizationMode = .read
            
            do {
                try self.viewModel.stopRecording()
                self.currentState = .recorded
            } catch {
                self.currentState = .ready
                self.showAlert(with: error)
            }
        }
    }
    
    private func startRecording() {
        viewModel.startRecording { [weak self] _, error in
            if let error = error {
                self?.showAlert(with: error)
                return
            }
            self?.currentState = .recording
            self?.chronometer = Chronometer()
            self?.chronometer?.start()
        }
    }
    
    private func displayAlertForRerecording() {
        let alertController = UIAlertController(
            title: "Confirm",
            message: "Would you like to discard the previous recording to start a new one?",
            preferredStyle: .alert
        )
        
        alertController.addAction(UIAlertAction(title: "Discard", style: .destructive, handler: { [weak self] _ in
            try? self?.viewModel.stopRecording()
            try? self?.viewModel.resetRecording()
            self?.startRecording()
        }))
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alertController, animated: true, completion: nil)
    }
}
