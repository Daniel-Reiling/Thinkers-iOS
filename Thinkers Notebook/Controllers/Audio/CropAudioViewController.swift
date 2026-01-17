//
//  CropAudioViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 29/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVFoundation
import UIKit

protocol CropAudioViewControllerDelegate: AnyObject {
    func cropAudioViewControllerDidCrop(item url: URL)
    func cropAudioViewControllerDidFinish(with error: Error)
}

class CropAudioViewController: UIViewController {
    enum AudioCropState {
        case playing
        case paused
        
        var audioVisualizationMode: AudioVisualizationView.AudioVisualizationMode {
            return .read
        }
    }
    
    public weak var delegate: CropAudioViewControllerDelegate?
    
    private let trimmer = TrimmerView()
    private let audioVisualizationView = AudioVisualizationView()
    private let timeLabel = UILabel()
    private let playButton = UIButton(type: .custom)
    private let cropButton = InsetsAwareButton(type: .custom)
    private let deleteButton = InsetsAwareButton(type: .custom)
    private let viewModel = AudioCaptureViewModel()
    private var state: AudioCropState = .paused
    
    let item: AVAsset!
    let itemURL: URL!
    var playbackTimeCheckerTimer: Timer?
    
    deinit {
        AudioPlayerManager.shared.audioPlayer?.stop()
    }
    
    init(with url: URL) {
        self.itemURL = url
        viewModel.currentAudioRecord = SoundRecord(audioFilePathLocal: url, meteringLevels: nil)
        self.item = AVURLAsset(
            url: url,
            options: [
                AVURLAssetPreferPreciseDurationAndTimingKey: true,
                AVURLAssetReferenceRestrictionsKey: 0
            ]
        )
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupNavigationBar()
        setupViewModel()
    }

    func setupView() {
        title = Strings.CropAudio.title
        view.backgroundColor = .systemBackground
        
        view.addSubview(trimmer)
        trimmer.addConstraint(fromLeft: 16, toRight: 16)
        trimmer.addConstraintHeight(42)
        trimmer.addConstraintFromBottomSafeArea()
        trimmer.backgroundColor = UIColor.tertiarySystemBackground
        trimmer.delegate = self
        trimmer.layer.cornerRadius = 4
        trimmer.clipsToBounds = true
        trimmer.waveView.loadMeteringLevels(from: itemURL) { _ in
            print("Loaded")
        }
        
        let keyPath = #keyPath(AVAsset.duration)
        item.loadValuesAsynchronously(forKeys: [keyPath]) { [weak self, weak item] in
            DispatchQueue.main.async {
                var error: NSError?
                if let status = item?.statusOfValue(forKey: keyPath, error: &error) {
                    switch status {
                    case .loaded:
                        self?.trimmer.asset = item
                    case .failed:
                        print("Failed to load duration: \(error?.localizedDescription ?? "")")
                    case .cancelled:
                        print("Cancelled")
                    default:
                        print("Unknown")
                    }
                }
            }
        }
        
        view.addSubview(audioVisualizationView)
        audioVisualizationView.addConstraint(fromLeft: 0, toRight: 0)
        audioVisualizationView.addConstraintHeight(200)
        audioVisualizationView.addConstraintFromTopSafeArea(constant: 171)
        audioVisualizationView.backgroundColor = .clear
        audioVisualizationView.duration = item.duration
        audioVisualizationView.drawScaleView = true
        audioVisualizationView.loadMeteringLevels(from: itemURL) { [weak self] in
            self?.viewModel.currentAudioRecord?.meteringLevels = $0
        }
        
        let overlay = UIView()
        overlay.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.6)
        audioVisualizationView.addSubview(overlay)
        overlay.addConstraint(fromLeft: 0, toRight: 0)
        overlay.addConstraintFromBottom(0)
        overlay.addConstraintHeight(100)
        
        view.addSubview(timeLabel)
        timeLabel.addConstraintFromViewBottom(audioVisualizationView, distance: 21)
        timeLabel.addConstraintCenteringX()
        timeLabel.font = UIFont.systemFont(ofSize: 35, weight: .bold)
        timeLabel.text = "00:00"
        
        let config = UIImage.SymbolConfiguration(pointSize: 36)
        playButton.setImage(.playFill, for: .normal, configuration: config)
        playButton.setImage(.pauseFill, for: .selected, configuration: config)
        playButton.contentMode = .scaleAspectFill
        playButton.tintColor = Asset.controlColor.color
        view.addSubview(playButton)
        playButton.addConstraintWidth(36, height: 36)
        playButton.addConstraintFromViewBottom(timeLabel, distance: 20)
        playButton.addConstraintCenteringX()
        playButton.add(for: .touchUpInside) { [weak self, weak playButton] in
            guard let self = self, let playButton = playButton else { return }
            
            playButton.isSelected.toggle()
            
            switch self.state {
            case .paused:
                do {
                    let from = self.trimmer.startTime ?? .zero
                    let duration = try self.viewModel.startPlaying(from: from.seconds)
                    self.state = .playing
                    self.audioVisualizationView.meteringLevels = self.viewModel.currentAudioRecord!.meteringLevels
                    self.audioVisualizationView.play(for: duration)
                } catch {
                    self.showAlert(with: error)
                }
            case .playing:
                do {
                    try self.viewModel.pausePlaying()
                    self.state = .paused
                    self.audioVisualizationView.pause()
                } catch {
                    self.showAlert(with: error)
                }
            }
        }
        
        cropButton.setTitle(Strings.CropAudio.crop, for: .normal)
        cropButton.backgroundColor = UIColor.primaryColor.withAlphaComponent(0.1)
        cropButton.setTitleColor(.primaryColor, for: .normal)
        cropButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
        cropButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        cropButton.layer.cornerRadius = 5
        cropButton.add(for: .touchUpInside) { [weak self] in
            self?.crop()
        }
        
        view.addSubview(cropButton)
        cropButton.addConstraintFromViewRight(playButton, distance: 49)
        cropButton.addConstraintCenteringY(playButton, offset: 0)
        
        deleteButton.setTitle(Strings.CropAudio.delete, for: .normal)
        deleteButton.backgroundColor = UIColor.primaryColor.withAlphaComponent(0.1)
        deleteButton.setTitleColor(.primaryColor, for: .normal)
        deleteButton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
        deleteButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        deleteButton.layer.cornerRadius = 5
        
        view.addSubview(deleteButton)
        deleteButton.addConstraintFromViewLeft(playButton, distance: 38)
        deleteButton.addConstraintCenteringY(playButton, offset: 0)
        deleteButton.add(for: .touchUpInside) { [weak self] in
            AlertManager.shared.deletePermanently(title: Strings.CropAudio.Delete.confimration, text: "") {
                // Delete the file locally
                self?.dismiss(animated: true, completion: nil)
            }
        }
    }
    
    private func crop() {

        guard
            let startTime = trimmer.startTime,
            let endTime = trimmer.endTime,
            let exportSession = AVAssetExportSession(asset: item, presetName: AVAssetExportPresetAppleM4A)
        else { return }
        
        exportSession.outputURL = itemURL
        exportSession.outputFileType = .m4a
        exportSession.timeRange = CMTimeRangeMake(start: startTime, duration: endTime - startTime)

        // Remove current item at URL
        do {
            try FileManager.default.removeItem(at: itemURL)
        } catch {
            print(error.localizedDescription)
        }
        
        exportSession.exportAsynchronously { [weak self] in
            guard let this = self else { return }
            if exportSession.status == AVAssetExportSession.Status.completed {
                DispatchQueue.main.async {
                    this.delegate?.cropAudioViewControllerDidCrop(item: this.itemURL)
                }
            } else {
                if let systemError = exportSession.error {
                    DispatchQueue.main.async {
                        this.delegate?.cropAudioViewControllerDidFinish(with: systemError)
                    }
                }
            }
        }
    }
    
    private func setupViewModel() {
        viewModel.currentTimeDidUpdate = { [weak self] time in
            self?.updateTimerLabel(with: time)
        }
        
        viewModel.audioDidFinish = { [weak self] in
            self?.state = .paused
            self?.playButton.isSelected = false
            self?.audioVisualizationView.stop()
        }
    }
    
    private func updateTimerLabel(with time: Double) {
        let minutes = Int(time) / 60 % 60
        let seconds = Int(time) % 60
        timeLabel.text = String(format: "%02i:%02i", minutes, seconds)
    }
    
    func setupNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel,
                                                           target: self,
                                                           action: #selector(cancel(sender:)))
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .save,
                                                            target: self,
                                                            action: #selector(save(sender:)))
    }
    
    private func onExit() {
        stopPlaybackTimeChecker()
    }
    
    @objc private func cancel(sender: UIBarButtonItem) {
        onExit()
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func save(sender: UIBarButtonItem) {
        onExit()
        dismiss(animated: true, completion: nil)
    }
    
    func startPlaybackTimeChecker() {
        
        stopPlaybackTimeChecker()
        playbackTimeCheckerTimer = Timer.scheduledTimer(timeInterval: 0.1,
                                                        target: self,
                                                        selector: #selector(CropAudioViewController.onPlaybackTimeChecker),
                                                        userInfo: nil,
                                                        repeats: true)
    }
    
    func stopPlaybackTimeChecker() {
        playbackTimeCheckerTimer?.invalidate()
        playbackTimeCheckerTimer = nil
    }
    
    @objc func onPlaybackTimeChecker() {
        guard let startTime = trimmer.startTime, let endTime = trimmer.endTime, let player = AudioPlayerManager.shared.audioPlayer else {
            return
        }
        
        let playBackTime = CMTime(seconds: player.currentTime, preferredTimescale: 1000)
        trimmer.seek(to: playBackTime)
        updateTimerLabel(with: CMTimeGetSeconds(playBackTime))
        
        if playBackTime >= endTime {
            player.currentTime = CMTimeGetSeconds(startTime)
            trimmer.seek(to: startTime)
            pause(startTime)
        }
    }
}

extension CropAudioViewController: TrimmerViewDelegate {
    func positionBarStoppedMoving(_ playerTime: CMTime) {
        do {
            let player = AudioPlayerManager.shared.audioPlayer
            player?.currentTime = CMTimeGetSeconds(playerTime)
            _ = try self.viewModel.startPlaying()
            let trimmedDuration = (trimmer.endTime! - trimmer.startTime!).seconds
            if let player = player {
                audioVisualizationView.info = (player.currentTime, player.duration)
            }
            audioVisualizationView.play(for: trimmedDuration)
            state = .playing
            playButton.isSelected = true
            startPlaybackTimeChecker()
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func pause(_ playerTime: CMTime) {
        let player = AudioPlayerManager.shared.audioPlayer
        player?.pause()
        state = .paused
        playButton.isSelected = false
        player?.currentTime = CMTimeGetSeconds(playerTime)
        let duration = (trimmer.endTime! - trimmer.startTime!).seconds
        print(duration)
    }
    
    func didChangePositionBar(_ playerTime: CMTime) {
        stopPlaybackTimeChecker()
        pause(playerTime)
    }
}
