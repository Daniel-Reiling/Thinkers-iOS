//
//  FolderSelectionOnboardingViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit

class FolderSelectionOnboardingViewController: UIViewController {

    // MARK: - UI
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Organize your Idea"
        label.font = UIFont.preferredFont(for: .title2, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Choose your custom folder style."
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    lazy var continueButton: ElevatedButton = {
        let button = ElevatedButton(frame: .zero)
        button.setTitle("Create Folder", for: .normal)
        button.setTitleColor(.systemOrange, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .bold)
        button.addTarget(self, action: #selector(onCreateFolder), for: .touchUpInside)
        return button
    }()

    lazy var exampleFolder: UIView = {
        let view = UIView()
        view.backgroundColor = .red
        return view
    }()

    var collectionView: UICollectionView!
    lazy var collectionViewContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    lazy var gradientMask: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [UIColor.clear.cgColor, UIColor.white.cgColor, UIColor.white.cgColor, UIColor.clear.cgColor]
        layer.locations = [0, 0.3, 0.7, 1]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        return layer
    }()

    // MARK: - Private Properties
    let exampleFolderViewModel = OnboardingFolderViewModel()
    let folders = OnboardingFolderOptions.regularFolders()
    let foldersExamples: [(UIColor?, UIImage?)] = [
        (FolderColor.red.uiColor(), nil),
        (FolderColor.blue.uiColor(), nil),
        (FolderColor.green.uiColor(), nil),
        (FolderColor.orange.uiColor(), nil),
        (FolderColor.purple.uiColor(), nil),
        (FolderColor.teal.uiColor(), nil),
        (nil, UIImage(named: "onboarding_1")),
        (nil, UIImage(named: "onboarding_2")),
        (nil, UIImage(named: "onboarding_3")),
        (nil, UIImage(named: "onboarding_4")),
        (nil, UIImage(named: "onboarding_5")),
        (nil, UIImage(named: "onboarding_6"))
    ]

    var selectedExampleFolder: Int = 0 {
        didSet {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()

            exampleFolderViewModel.color = foldersExamples[selectedExampleFolder].0
            exampleFolderViewModel.image = foldersExamples[selectedExampleFolder].1
        }
    }

    let tempNote: TemporaryOnboardingNote!

    // MARK: - Initializers
    init(tempNote: TemporaryOnboardingNote) {
        self.tempNote = tempNote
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

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientMask.frame = collectionViewContainer.bounds
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationItem.title = ""

        let skipButton = UIBarButtonItem(title: "Skip", style: .plain, target: self, action: #selector(onSkip))
        navigationItem.rightBarButtonItem = skipButton
    }

    private func setupCollectionView() {

        let layout = UPCarouselFlowLayout()
        layout.itemSize = CGSize(width: 50, height: 50)
        layout.spacingMode = .fixed(spacing: 20)
        layout.sideItemAlpha = 1
        layout.scrollDirection = .horizontal

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(cellType: CircleCollectionViewCell.self)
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

        view.addSubview(exampleFolder)
        exampleFolder.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            exampleFolder.heightAnchor.constraint(equalToConstant: 200),
            exampleFolder.widthAnchor.constraint(equalToConstant: 200),
            exampleFolder.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50),
            exampleFolder.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        // Set up example fodler view
        let folderImageViewController = UIHostingController(rootView: OnboardingFolderView(viewModel: exampleFolderViewModel))
        exampleFolder.addSubview(folderImageViewController.view)
        folderImageViewController.view.backgroundColor = .customSystemBackground
        folderImageViewController.view.addConstraintFill()
        exampleFolderViewModel.color = FolderColor.red.uiColor()
        exampleFolder.isUserInteractionEnabled = false

        collectionViewContainer.addSubview(collectionView)
        collectionView.addConstraintFill()

        view.addSubview(collectionViewContainer)
        collectionViewContainer.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionViewContainer.topAnchor.constraint(equalTo: exampleFolder.bottomAnchor, constant: (16 - 175)),
            collectionViewContainer.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            collectionViewContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            collectionViewContainer.heightAnchor.constraint(equalToConstant: 400)
        ])

        collectionViewContainer.layer.mask = gradientMask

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

    // MARK: - Handlers
    @objc func onCreateFolder() {
        let folder = folders[selectedExampleFolder]
        let imageBackground = foldersExamples[selectedExampleFolder].1
        let tempFolder = TemporaryOnboaringFolder(backgroundColor: folder.backgroundColor, backgroundImageURL: folder.backgroundImageURL, backgroundImage: imageBackground)
        let successViewController = OnboardingSuccessViewController(tempFolder: tempFolder, tempNote: self.tempNote)
        self.show(successViewController, sender: nil)
    }

    @objc func onSkip() {
        Logger.event(.onboardingSkipped)
        let loginViewController = LoginViewController()
        show(loginViewController, sender: self)
    }
}

extension FolderSelectionOnboardingViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return foldersExamples.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: CircleCollectionViewCell.self)
        cell.viewModel.color = foldersExamples[indexPath.row].0
        cell.viewModel.image = foldersExamples[indexPath.row].1
        return cell
    }
}

extension FolderSelectionOnboardingViewController: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let centerPoint = CGPoint(x: collectionView.bounds.midX, y: collectionView.bounds.midY)
        guard let indexPath = collectionView.indexPathForItem(at: centerPoint) else { return }

        // Check if same as current example
        if indexPath.row != selectedExampleFolder {
            selectedExampleFolder = indexPath.row
        }
    }
}

extension FolderSelectionOnboardingViewController: UICollectionViewDelegate {

}
