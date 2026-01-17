//
//  OnboardingSuccessViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit

class OnboardingSuccessViewController: UIViewController {

    // MARK: - UI
    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "It's that simple!"
        label.font = UIFont.preferredFont(for: .title2, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Now go view, edit, or share your idea ... or capture another one"
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    lazy var createAccountButton: GradientButton = {
        let button = GradientButton(frame: .zero)
        button.setTitle("Create an Account", for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .bold)
        button.addTarget(self, action: #selector(onCreateAnAccount), for: .touchUpInside)
        button.alpha = 0.0
        return button
    }()

    lazy var folderContainer = UIView()

    lazy var folderLabel: UILabel = {
        let label = UILabel()
        label.text = "My First Folder"
        label.font = UIFont.preferredFont(for: .footnote, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 1
        return label
    }()

    lazy var noteImageView: NoteImageView = {
        let imageView = NoteImageView()
        return imageView
    }()

    lazy var noteLabel: UILabel = {
        let label = UILabel()
        label.text = "My First Capture"
        label.font = UIFont.preferredFont(for: .footnote, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()

    // MARK: - Private Properties
    let tempFolder: TemporaryOnboaringFolder
    let tempNote: TemporaryOnboardingNote

    let folderViewModel = OnboardingFolderViewModel()

    // MARK: - Initializers
    init(tempFolder: TemporaryOnboaringFolder, tempNote: TemporaryOnboardingNote) {
        self.tempFolder = tempFolder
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
        setupUI()
        addNoteImageView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.startAnimation()
        }
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationItem.title = ""

        let skipButton = UIBarButtonItem(title: "Skip", style: .plain, target: self, action: #selector(onSkip))
        navigationItem.rightBarButtonItem = skipButton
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

        view.addSubview(folderContainer)
        folderContainer.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            folderContainer.heightAnchor.constraint(equalToConstant: 150),
            folderContainer.widthAnchor.constraint(equalToConstant: 150),
            folderContainer.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -80
            ),
            folderContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        // Set up example fodler view
        let folderImageViewController = UIHostingController(rootView: OnboardingFolderView(viewModel: folderViewModel))
        folderContainer.addSubview(folderImageViewController.view)
        folderImageViewController.view.addConstraintFill()
        folderViewModel.color = tempFolder.backgroundColor?.uiColor()
        folderViewModel.image = tempFolder.backgroundImage
        folderContainer.isUserInteractionEnabled = false

        folderContainer.backgroundColor = .clear
        folderImageViewController.view.backgroundColor = .clear

        view.addSubview(folderLabel)
        folderLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            folderLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            folderLabel.topAnchor.constraint(equalTo: folderContainer.bottomAnchor, constant: 0)
        ])

        let buttonStackView = UIStackView(arrangedSubviews: [createAccountButton])
        buttonStackView.axis = .vertical
        buttonStackView.spacing = 20

        view.addSubview(buttonStackView)
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            createAccountButton.heightAnchor.constraint(equalToConstant: 50),
            buttonStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            buttonStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            buttonStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])
    }

    private func addNoteImageView() {

        // Configure note image view
        noteImageView.configure(tempNote)
        noteImageView.layer.cornerRadius = 6
        noteImageView.clipsToBounds = true

        // Set note image view initial position
        view.insertSubview(noteImageView, belowSubview: folderContainer)

        let size = CGSize(width: 120, height: 120)
        noteImageView.frame = CGRect(x: ((view.bounds.width / 2) - (size.width / 2)), y: ((view.bounds.height / 2) + (size.height / 2)), width: size.width, height: size.height)

        // Add title for note under image view
        view.addSubview(noteLabel)
        noteLabel.frame = CGRect(x: (view.bounds.width / 2) - 75, y: ((view.bounds.height / 2) + (size.height / 2) + (size.height + 10)), width: 150, height: 30)
    }

    // MARK: - Animation Biz 🎨
    private func startAnimation() {

        // Fade out note title
        let duration = 1.5

        UIView.animate(withDuration: 0.2, animations: {
            self.noteLabel.alpha = 0.0
        })

        // Move note into folder
        let path = createCurvePath().cgPath
        let anim: CAKeyframeAnimation = CAKeyframeAnimation(keyPath: "position")
        anim.path = path
        anim.repeatCount = 0
        anim.duration = duration
        anim.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)

        noteImageView.layer.add(anim, forKey: "positionanimat")
        noteImageView.center = CGPoint(x: folderContainer.center.x, y: folderContainer.center.y - 10)

        UIView.animate(withDuration: duration, delay: 0.0, animations: {
            self.noteImageView.transform = CGAffineTransform(rotationAngle: -1 * (CGFloat.pi / 16))
        })

        // Animated in create an account button
        UIView.animate(withDuration: 0.2, delay: duration, animations: {
            self.createAccountButton.alpha = 1.0
        })
    }

    func createCurvePath() -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: noteImageView.center)
        path.addQuadCurve(to: CGPoint(x: folderContainer.center.x, y: folderContainer.center.y - 10), controlPoint: CGPoint(x: folderContainer.center.x + 400, y: folderContainer.center.y - 50))
        return path
    }

    // MARK: - Handlers
    @objc func onCreateAnAccount() {

        Logger.event(.onboardingCompleted)

        let loginViewController = LoginViewController()
        loginViewController.tempFolder = tempFolder
        loginViewController.tempNote = tempNote
        show(loginViewController, sender: nil)
    }

    @objc func onSkip() {
        Logger.event(.onboardingSkipped)
        let loginViewController = LoginViewController()
        show(loginViewController, sender: self)
    }
}
