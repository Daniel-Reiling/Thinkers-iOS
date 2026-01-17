//
//  FirstCaptureOnboardingViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit

class FirstCaptureOnboardingViewController: UIViewController {

    // MARK: - UI
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Capture your Idea"
        label.font = UIFont.preferredFont(for: .title2, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Select a capture type below."
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    lazy var continueButton: ElevatedButton = {
        let button = ElevatedButton(frame: .zero)
        button.setTitle("Capture now", for: .normal)
        button.setTitleColor(.systemOrange, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .bold)
        button.addTarget(self, action: #selector(onCapture), for: .touchUpInside)
        return button
    }()

    var collectionView: UICollectionView!

    lazy var captureLabel: UILabel = {
        let label = UILabel()
        label.text = "Whiteboard"
        label.font = UIFont.preferredFont(for: .headline, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 1
        return label
    }()

    // MARK: - Private Properties
    let noteTypes = [
        NoteType.thinkersNote,
        NoteType.photoNote,
        NoteType.documentNote,
        NoteType.whiteboardNote,
        NoteType.audioNote,
        NoteType.videoNote
    ]

    var selectedType: Int = 0 {
        didSet {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            captureLabel.text = noteTypes[selectedType].title()
            captureLabel.textColor = noteTypes[selectedType].color()
        }
    }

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
        setupCollectionView()
        setupUI()
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationItem.title = ""

        let skipButton = UIBarButtonItem(title: "Skip", style: .plain, target: self, action: #selector(onSkip))
        navigationItem.rightBarButtonItem = skipButton
    }

    private func setupCollectionView() {

        let layout = UPCarouselFlowLayout()
        layout.itemSize = CGSize(width: 200, height: 200)
        layout.spacingMode = .fixed(spacing: 20)
        layout.sideItemAlpha = 1
        layout.scrollDirection = .horizontal

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(cellType: OnboardingCaptureCollectionViewCell.self)
        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
    }

    private func setupUI() {
        
        view.backgroundColor = .customSystemBackground

        let titleStackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        titleStackView.axis = .vertical
        titleStackView.spacing = 20

        view.addSubview(titleStackView)
        titleStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            titleStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])

        // Set up collection view
        view.addSubview(collectionView)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.heightAnchor.constraint(equalToConstant: 400),
            collectionView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])

        view.addSubview(captureLabel)
        captureLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            captureLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            captureLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 140)
        ])

        captureLabel.text = noteTypes[selectedType].title()
        captureLabel.textColor = noteTypes[selectedType].color()

        let buttonStackView = UIStackView(arrangedSubviews: [continueButton])
        buttonStackView.axis = .vertical
        buttonStackView.spacing = 20

        view.addSubview(buttonStackView)
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            continueButton.heightAnchor.constraint(equalToConstant: 50),
            buttonStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            buttonStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])
    }

    private func typeSelected(_ type: NoteType) {

        Logger.event(.onboardingStartedNoteCapture, parameters: [
            "note_type": type.rawValue
        ])

        capture(type) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let error):
                Logger.log(level: .error, "Could not capture something: \(error.localizedDescription)")
            case .success(let tempNote):
                let folderViewController = FolderSelectionOnboardingViewController(tempNote: tempNote)

                Logger.event(.onboardingCompletedNoteCapture, parameters: [
                    "note_type": type.rawValue
                ])

                self.show(folderViewController, sender: nil)
            }
        }
    }

    // MARK: - Handlers
    @objc func onCapture() {
        typeSelected(noteTypes[selectedType])
    }

    @objc func onSkip() {
        Logger.event(.onboardingSkipped)
        let loginViewController = LoginViewController()
        show(loginViewController, sender: self)
    }
}

// MARK: - UICollectionViewDataSource
extension FirstCaptureOnboardingViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return noteTypes.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: OnboardingCaptureCollectionViewCell.self)
        cell.imageView.image = noteTypes[indexPath.row].icon()
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension FirstCaptureOnboardingViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        typeSelected(noteTypes[indexPath.row])
    }
}

// MARK: - UIScrollViewDelegate
extension FirstCaptureOnboardingViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let centerPoint = CGPoint(x: collectionView.bounds.midX, y: collectionView.bounds.midY)
        guard let indexPath = collectionView.indexPathForItem(at: centerPoint) else { return }

        // Check if same as current example
        if indexPath.row != selectedType {
            selectedType = indexPath.row
        }
    }
}

extension FirstCaptureOnboardingViewController {

    private func capture(_ type: NoteType, completion: @escaping ((Result<TemporaryOnboardingNote, Error>) -> Void)) {
        switch type {
        case .photoNote:
            ImagePickerController.shared.captureImageFromController(self, fromSource: .camera) { (controller, result) in

                DispatchQueue.main.async {
                    controller.dismiss(animated: true, completion: nil)
                }

                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let image):
                    let tempNote = TemporaryOnboardingNote(type: .photoNote, images: [image])
                    completion(.success(tempNote))
                }
            }
        case .thinkersNote:
            let scannerViewController = TNScannerViewController()
            scannerViewController.modalPresentationStyle = .fullScreen
            scannerViewController.onCompletion = { result in

                DispatchQueue.main.async {
                    scannerViewController.dismiss(animated: true, completion: nil)
                }

                switch result {
                case .failure(let error):
                    completion(.failure(error))

                case .success(let scanResult):
                    let images = scanResult.images
                    let tempNote = TemporaryOnboardingNote(type: .thinkersNote, images: images)
                    completion(.success(tempNote))
                }
            }
            present(scannerViewController, animated: true, completion: nil)

        case .audioNote:
            AudioCaptureViewController().captureAudioFromController(self) { result in

                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let params):
                    let urlString = params.0.absoluteString
                    let tempNote = TemporaryOnboardingNote(type: .audioNote, audioFileURL: urlString)
                    completion(.success(tempNote))
                }
            }

        case .videoNote:
            ImagePickerController.shared.captureVideoFromController(self, fromSource: .camera) { (controller, result) in

                DispatchQueue.main.async {
                    controller.dismiss(animated: true, completion: nil)
                }

                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let url):
                    let tempNote = TemporaryOnboardingNote(type: .videoNote, videoFileURL: url.absoluteString)
                    completion(.success(tempNote))
                }
            }

        case .whiteboardNote:
            ImagePickerController.shared.captureImageFromController(self, fromSource: .camera) { (controller, result) in

                DispatchQueue.main.async {
                    controller.dismiss(animated: true, completion: nil)
                }

                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let image):
                    let tempNote = TemporaryOnboardingNote(type: .whiteboardNote, images: [image])
                    completion(.success(tempNote))
                }
            }

        case .documentNote:
            VisionDocumentScanner.shared.captureDocumentsFromController(self) { (controller, result) in

                DispatchQueue.main.async {
                    controller.dismiss(animated: true, completion: nil)
                }

                switch result {
                case .failure(let error):
                    completion(.failure(error))
                case .success(let images):
                    let tempNote = TemporaryOnboardingNote(type: .documentNote, images: images)
                    completion(.success(tempNote))
                }
            }

        default:
            break
        }
    }
}
