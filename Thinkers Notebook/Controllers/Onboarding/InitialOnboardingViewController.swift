//
//  InitialOnboardingViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseAnalytics
import SwiftUI
import UIKit

class InitialOnboardingViewController: UIViewController {

    // MARK: - UI
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "The App for Thinkers"
        label.font = UIFont.preferredFont(for: .title1, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Capture, organize, and collaborate like never before."
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var startCapturingButton: GradientButton = {
        let button = GradientButton(frame: .zero)
        button.setTitle("Get Started", for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .bold)
        button.addTarget(self, action: #selector(onGetStarted), for: .touchUpInside)
        return button
    }()

    lazy var loginButton: ElevatedButton = {
        let button = ElevatedButton(frame: .zero)
        button.setTitle("Access Your Account", for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .bold)
        button.addTarget(self, action: #selector(onLogin), for: .touchUpInside)
        return button
    }()

    lazy var videoView: VideoView = {
        let view = VideoView()
        view.rate = 1.75
        return view
    }()

    // MARK: - Initializers
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupUI()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startVideo()
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationItem.title = ""
    }

    private func setupUI() {

        view.backgroundColor = .customSystemBackground

        let buttonStackView = UIStackView(arrangedSubviews: [startCapturingButton, loginButton])
        buttonStackView.axis = .vertical
        buttonStackView.spacing = 20

        view.addSubview(buttonStackView)
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([

            startCapturingButton.heightAnchor.constraint(equalToConstant: 50),
            loginButton.heightAnchor.constraint(equalToConstant: 50),

            buttonStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            buttonStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])

        let titleStackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        titleStackView.axis = .vertical
        titleStackView.spacing = 20

        view.addSubview(titleStackView)
        titleStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleStackView.bottomAnchor.constraint(equalTo: buttonStackView.topAnchor, constant: -32),
            titleStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            titleStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])

        titleStackView.setContentHuggingPriority(.defaultHigh, for: .vertical)
        buttonStackView.setContentHuggingPriority(.defaultHigh, for: .vertical)

        view.addSubview(videoView)
        videoView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            videoView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            videoView.bottomAnchor.constraint(equalTo: titleStackView.topAnchor, constant: -16),
            videoView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            videoView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])

        videoView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
    }

    private func startVideo() {
        let path = traitCollection.userInterfaceStyle == .light ?
            Bundle.main.path(forResource: "onboarding_video_light", ofType: "mov") :
            Bundle.main.path(forResource: "onboarding_video_dark", ofType: "mov")

        if let videoPath = path {
            let videoURL = URL(fileURLWithPath: videoPath)
            videoView.set(videoURL, onViewController: self)
        }
    }

    // MARK: - Handlers
    @objc func onLogin() {
        Logger.event(.onboardingSkipped)
        let loginViewController = LoginViewController()
        show(loginViewController, sender: self)
    }

    @objc func onGetStarted() {
        Logger.event(.onboardingStarted)
        let firstCaptureViewController = FirstCaptureOnboardingViewController()
        show(firstCaptureViewController, sender: self)
    }
}
