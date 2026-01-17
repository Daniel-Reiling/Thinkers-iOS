//
//  NoteAudioContentView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AVKit
import UIKit

class NoteAudioContentView: UIView {

    enum AudioState {
        case playing
        case paused
    }

    // MARK: - UI
    private let playButton = UIButton(type: .custom)
    private let goBackwardButton = UIButton(type: .custom)
    private let goForwardButton = UIButton(type: .custom)
    private let slider = UISlider()
    private let airplay = UIButton(type: .custom)
    private let routerPickerView = AVRoutePickerView()

    lazy var audioVisualizationView: AudioVisualizationView = {
        let view = AudioVisualizationView()
        return view
    }()

    private let viewModel = AudioCaptureViewModel()
    private var url: URL?
    private (set) var currentState: AudioState = .paused

    // MARK: - Public Properties
    var cropButtonSelected: ((URL) -> Void)?
    var airplayButtonSelected: (() -> Void)?
    var commentsButtonSelected: (() -> Void)?

    // MARK: - UIView
    init() {
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(audioVisualizationView)
        audioVisualizationView.backgroundColor = .clear
        audioVisualizationView.addConstraint(fromLeft: 0.0, toRight: 0.0)
        audioVisualizationView.addConstraintFromTop(10.0)
        audioVisualizationView.addConstraintHeight(150)

        let config = UIImage.SymbolConfiguration(pointSize: 36)
        playButton.setImage(.playFill, for: .normal, configuration: config)
        playButton.setImage(.pauseFill, for: .selected, configuration: config)
        playButton.contentMode = .scaleAspectFill
        playButton.tintColor = Asset.controlColor.color
        addSubview(playButton)
        playButton.addConstraintWidth(36, height: 36)
        playButton.addConstraintFromViewBottom(audioVisualizationView, distance: 0)
        playButton.addConstraintCenteringX()
        playButton.isHidden = false
        playButton.add(for: .touchUpInside) { [weak self] in
            guard let self = self else { return }
            self.playButtonSelected()
        }

        let config1 = UIImage.SymbolConfiguration(pointSize: 24)

        goBackwardButton.setPreferredSymbolConfiguration(config1, forImageIn: .normal)
        goForwardButton.setPreferredSymbolConfiguration(config1, forImageIn: .normal)

        goBackwardButton.setImage(.gobackward15, for: .normal)
        goBackwardButton.tintColor = Asset.controlColor.color
        goForwardButton.setImage(.goforward15, for: .normal)
        goForwardButton.tintColor = Asset.controlColor.color

        addSubview(goBackwardButton)
        addSubview(goForwardButton)

        goForwardButton.addConstraintFromViewRight(playButton, distance: 28)
        goBackwardButton.addConstraintFromViewLeft(playButton, distance: 28)
        goForwardButton.addConstraintCenteringY(playButton, offset: 0)
        goBackwardButton.addConstraintCenteringY(playButton, offset: 0)

        slider.tintColor = UIColor.systemOrange
        slider.value = AudioPlayerManager.shared.audioPlayer?.volume ?? 1.0
        slider.add(for: .valueChanged) { [weak slider] in
            AudioPlayerManager.shared.audioPlayer?.volume = slider?.value ?? 0
        }
        addSubview(slider)
        slider.addConstraintFromViewBottom(playButton, distance: 16)

        let quieter = UIButton(type: .custom)
        quieter.setPreferredSymbolConfiguration(config1, forImageIn: .normal)

        let louder = UIButton(type: .custom)
        louder.setPreferredSymbolConfiguration(config1, forImageIn: .normal)

        addSubview(views: quieter, louder)

        quieter.setImage(.speakerFill, for: .normal)
        quieter.tintColor = UIColor.secondaryLabel
        louder.setImage(.speaker3Fill, for: .normal)
        louder.tintColor = UIColor.secondaryLabel

        quieter.addConstraintFromViewLeft(slider, distance: 16)
        quieter.addConstraintCenteringY(slider, offset: 0)
        quieter.addConstraintFromLeft(16)
        louder.addConstraintFromViewRight(slider, distance: 16)
        louder.addConstraintCenteringY(slider, offset: 0)
        louder.addConstraintFromRight(16)

        let separator = UIView()
        separator.backgroundColor = .separator
        addSubview(views: separator)
        separator.addConstraint(fromLeft: 0, toRight: 0)
        separator.addConstraintHeight(1)
        separator.addConstraintFromViewBottom(slider, distance: 16)

        airplay.setPreferredSymbolConfiguration(config1, forImageIn: .normal)
        airplay.setImage(.airplayaudio, for: .normal)
        airplay.tintColor = UIColor.systemOrange
        addSubview(views: airplay)
        airplay.addConstraintCenteringX()
        airplay.addConstraintFromViewBottom(separator, distance: 30)
        airplay.addConstraintFromBottom(0)
        airplay.add(for: .touchUpInside) { [weak self] in
            self?.airplayButtonSelected?()
            self?.routerPickerView.present()
        }

        airplay.addSubview(routerPickerView)
        routerPickerView.addConstraintFill()
        routerPickerView.isHidden = true
        routerPickerView.tintColor = .gray
        routerPickerView.activeTintColor = .white
        routerPickerView.prioritizesVideoDevices = true

        let crop = UIButton(type: .custom)
        crop.setPreferredSymbolConfiguration(config1, forImageIn: .normal)
        crop.setImage(.selectionPinInOut, for: .normal)
        crop.tintColor = UIColor.systemOrange
        addSubview(views: crop)
        crop.addConstraintFromViewLeft(airplay, distance: 60)
        crop.addConstraintCenteringY(airplay, offset: 0)
        crop.add(for: .touchUpInside) { [weak self] in
            guard let self = self, let url = self.url else { return }
            self.cropButtonSelected?(url)
        }

        let comments = UIButton(type: .custom)
        comments.setPreferredSymbolConfiguration(config1, forImageIn: .normal)
        comments.setImage(.captionsBubble, for: .normal)
        comments.tintColor = UIColor.systemOrange
        addSubview(views: comments)
        comments.addConstraintFromViewRight(airplay, distance: 60)
        comments.addConstraintCenteringY(airplay, offset: 0)
        comments.add(for: .touchUpInside) { [weak self] in
            self?.commentsButtonSelected?()
        }

        goForwardButton.add(for: .touchUpInside) { [weak self] in
            guard let info = try? self?.viewModel.goForward() else { return }
            self?.audioVisualizationView.info = info
        }
        
        goBackwardButton.add(for: .touchUpInside) { [weak self] in
            guard let info = try? self?.viewModel.goBackward() else { return }
            self?.audioVisualizationView.info = info
        }
    }

    private func playButtonSelected() {
        playButton.isSelected.toggle()

        switch self.currentState {
        case .paused:
            do {
                let duration = try self.viewModel.startPlaying()
                self.currentState = .playing
                self.audioVisualizationView.play(for: duration)
            } catch {
                print(error.localizedDescription)
            }
        case .playing:
            do {
                try self.viewModel.pausePlaying()
                self.currentState = .paused
                self.audioVisualizationView.pause()
            } catch {
                print(error.localizedDescription)
            }
        }
    }

    // MARK: - Public Methods
    func configure(audioClipName: String) {
        AudioTools.getAudioClipNamed(audioClipName) { [weak self] (result) in
            guard let self = self else { return }
            switch result {
            case .success(let audioURL):
                self.url = audioURL
                self.audioVisualizationView.loadMeteringLevels(from: audioURL) { _ in
                    Logger.log(level: .debug, "Loaded audio metering levels.")
                }
                self.viewModel.currentAudioRecord = SoundRecord(audioFilePathLocal: audioURL, meteringLevels: nil)
                self.viewModel.audioDidFinish = { [weak self] in
                    self?.currentState = .paused
                    self?.playButton.isSelected = false
                    self?.audioVisualizationView.stop()
                }
            case .failure:
                Logger.log(level: .warn, "ERROR: Could not load audio clip with name: \(audioClipName)")
            }
        }
    }
}

extension AVRoutePickerView {
    func present() {
        let routePickerButton = subviews.first(where: { $0 is UIButton }) as? UIButton
        routePickerButton?.sendActions(for: .touchUpInside)
    }
}
