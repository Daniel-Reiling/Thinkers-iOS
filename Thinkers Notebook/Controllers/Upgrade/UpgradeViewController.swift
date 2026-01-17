//
//  UpgradeViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import SwiftyGif

class UpgradeViewController: UIViewController {

    // MARK: - UI
    let scrollView = UIScrollView()
    let contentView = UIView()

    let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20.0
        return stackView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Import your Notes"
        label.font = UIFont.preferredFont(for: .title1, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Welcome back!"
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    lazy var videoView: VideoView = {
        let videoView = VideoView()
        videoView.loop = true
        return videoView
    }()

    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    let upgradeButton: UIButton = {
        let button = UIButton()
        button.setTitle("Import My Notes", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        button.backgroundColor = .systemOrange
        button.layer.cornerRadius = 5
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(onUpgrade), for: .touchUpInside)
        return button
    }()

    lazy var freshButton: UIButton = {
        let button = UIButton()
        button.setTitle("Delete Notes...", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        button.backgroundColor = .secondaryLabel
        button.layer.cornerRadius = 5
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(onFreshStart), for: .touchUpInside)
        return button
    }()

    // MARK: - Private Properties
    private var paragraphs: [String] = [
        "We have an upgraded version of the THINKERS App with several new and exciting features.",
        "We recommend that you import your notes from the previous version of the app so you can use them in this new version."
    ]

    private var updateManager = Version2UpgradeManager()

    // MARK: - Public Properties
    var onCompleted: ((Bool) -> Void)?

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
        setupScrollView()
        setupUI()
        loadGif()
    }

    // MARK: - UIViewController
    private func setupNavbar() {
        navigationController?.navigationBar.prefersLargeTitles = true

        navigationItem.title = "Import Your Notes"
        navigationItem.largeTitleDisplayMode = .always
    }

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true

        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 60, right: 0)

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        NSLayoutConstraint.activate([
            scrollView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            scrollView.widthAnchor.constraint(equalTo: view.widthAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor)
        ])
    }

    private func setupUI() {
        view.backgroundColor = .customSystemBackground

        contentView.addSubview(stackView)
        stackView.addConstraintFromTop(32, toBottom: 0)
        stackView.addConstraint(fromLeft: 16, toRight: 16)

        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(subtitleLabel)

        videoView.addConstraintHeight(300)
        stackView.addArrangedSubview(videoView)

        for paragraph in paragraphs {
            stackView.addArrangedSubview(descriptionLabel(paragraph))
        }

        upgradeButton.addConstraintHeight(50)
        stackView.addArrangedSubview(upgradeButton)

        freshButton.addConstraintHeight(50)
        stackView.addArrangedSubview(freshButton)
    }

    private func loadGif() {
        let path = traitCollection.userInterfaceStyle == .light ?
            Bundle.main.path(forResource: "import_video_light", ofType: "mov") :
            Bundle.main.path(forResource: "import_video_dark", ofType: "mov")

        if let videoPath = path {
            let videoURL = URL(fileURLWithPath: videoPath)
            videoView.set(videoURL, onViewController: self)
        }
    }

    private func descriptionLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        label.numberOfLines = 0
        return label
    }

    private func clearUserDefaultsKey() {
        UserDefaults.standard.removeObject(forKey: "launchCount")
    }

    private func deleteNotes() {

        Spinner.shared.show()

        updateManager.upgradeOnlyAccount { [weak self] (result) in
            Spinner.shared.hide()

            switch result {
            case .failure(let error):
                Logger.log(level: .error, "Could not upgrade user due to error: \(error.localizedDescription)")
                self?.onCompleted?(false)
            case .success(let user):
                Logger.log(level: .info, "Upgraded user: \(user.userID)")
                self?.clearUserDefaultsKey()
                self?.onCompleted?(true)
            }
        }
    }

    // MARK: - Handlers
    @objc func onFreshStart() {
        let alertController = UIAlertController(title: "Are you sure?", message: "Please confirm that you woould like to delete your notes from the previous version.", preferredStyle: .actionSheet)
        let confirmAction = UIAlertAction(title: "Delete Notes", style: .destructive, handler: { [weak self] _ in self?.deleteNotes() })
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alertController.addAction(confirmAction)
        alertController.addAction(cancelAction)
        present(alertController, animated: true, completion: nil)
    }

    @objc func onUpgrade() {

        Spinner.shared.showProgressSpinner()

        updateManager.upgradeAccount(progressUpdate: { (progress) in
            Spinner.shared.updateProgress(progress)
        }, completion: { [weak self] result in

            Spinner.shared.hide()

            switch result {
            case .failure(let error):
                Logger.log(level: .error, "Could not upgrade user due to error: \(error.localizedDescription)")
                self?.onCompleted?(false)
            case .success(let user):
                Logger.log(level: .info, "Upgraded user: \(user.userID)")
                self?.clearUserDefaultsKey()
                self?.onCompleted?(true)
            }
        })
    }
}
