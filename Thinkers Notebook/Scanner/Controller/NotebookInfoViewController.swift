//
//  NotebookInfoViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NotebookInfoViewController: BaseViewController {

    // MARK: - UI
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 30
        return stackView
    }()

    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "scan_info_header")
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 10.0
        imageView.clipsToBounds = true
        return imageView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "THINKERS Notebook"
        label.font = UIFont.preferredFont(for: .title1, weight: .bold)
        label.numberOfLines = 0
        return label
    }()

    lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Learn more about the optimizations of the thinkers notebook"
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        label.numberOfLines = 0
        return label
    }()

    lazy var actionButton: InsetsAwareButton = {
        let button = InsetsAwareButton()
        button.titleEdgeInsets = UIEdgeInsets(top: 10, left: 30, bottom: 10, right: 30)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .semibold)
        button.setTitle("THINKERS Notebook", for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = .secondarySystemBackground
        button.layer.cornerRadius = 10
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(openNotebookPage), for: .touchUpInside)
        return button
    }()

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupScrollView()
        setupUI()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(onCancel))
    }

    private func setupScrollView() {
        scrollView.alwaysBounceVertical = true
        scrollView.contentInsetAdjustmentBehavior = .automatic
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.contentInset.bottom = view.safeAreaInsets.bottom + 60.0 + 20.0
        scrollView.keyboardDismissMode = .interactive
        contentView.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupUI() {
        overrideUserInterfaceStyle = .dark
        view.backgroundColor = .systemBackground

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

        contentView.addSubview(mainStackView)
        mainStackView.addConstraintFromTop(16, toBottom: 16)
        mainStackView.addConstraintFromLeft(16, toRight: 16)

        imageView.addConstraintHeight(250)

        // Add items
        let mainTitleLabel = UILabel()
        mainTitleLabel.text = "Capture any handwritten note!"
        mainTitleLabel.font = UIFont.preferredFont(for: .title2, weight: .semibold)
        mainTitleLabel.numberOfLines = 0
        mainTitleLabel.textAlignment = .center

        let topStackView = UIStackView(arrangedSubviews: [imageView, mainTitleLabel])
        topStackView.axis = .vertical
        topStackView.spacing = 20

        let attributsBold = [
            NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16, weight: .bold)
        ]
        let attributsNormal = [
            NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16, weight: .regular)
        ]
//        var attributedString = NSMutableAttributedString(string: "Hi ", attributes:attributsNormal)
//        let boldStringPart = NSMutableAttributedString(string: "John", attributes:attributsBold)
//        attributedString.append(boldStringPart)

//        yourLabel.attributedText = attributedString

        mainStackView.addArrangedSubview(topStackView)

        let thinkerDescription = UILabel()

        let bold1 = NSMutableAttributedString(string: "THINKERS Notebook", attributes: attributsBold)
        let other1 = NSMutableAttributedString(string: " customers will enjoy unlimited auto-recognition and auto-capture of your THINKERS Notebook pages, plus handwriting recognition.", attributes: attributsNormal)
        bold1.append(other1)
        thinkerDescription.attributedText = bold1
//        thinkerDescription.text = "THINKERS Notebook customers will enjoy unlimited auto-recognition and auto-capture of your THINKERS Notebook pages, plus handwriting recognition."
//        thinkerDescription.textColor = .secondaryLabel
//        thinkerDescription.font = UIFont.preferredFont(for: .body, weight: .regular)
        thinkerDescription.textAlignment = .center
        thinkerDescription.numberOfLines = 0

        let firstStackView = UIStackView(arrangedSubviews: [thinkerDescription])
        firstStackView.axis = .vertical
        firstStackView.spacing = 20

        mainStackView.addArrangedSubview(firstStackView)

        // Bottom Section
        let otherDescription = UILabel()

        let bold2 = NSMutableAttributedString(string: "Other notebooks", attributes: attributsBold)
        let other2 = NSMutableAttributedString(string: " get unlimited standard captures. Upgrade to THINKERS+ for handwriting recognition.", attributes: attributsNormal)
        bold2.append(other2)
        otherDescription.attributedText = bold2

//        otherDescription.text = "Other notebooks get unlimited standard captures. Upgrade to THINKERS+ for handwriting recognition."
//        otherDescription.textColor = .secondaryLabel
//        otherDescription.font = UIFont.preferredFont(for: .body, weight: .regular)
        otherDescription.textAlignment = .center
        otherDescription.numberOfLines = 0

        let otherStackView = UIStackView(arrangedSubviews: [otherDescription])
        otherStackView.axis = .vertical
        otherStackView.spacing = 20

        mainStackView.addArrangedSubview(otherStackView)

        mainStackView.addArrangedSubview(actionButton)
    }

    // MARK: - Handlers
    @objc func openNotebookPage() {
        if let url = URL(string: GlobalConstants.Links.notebook) {
            openWebURL(url)
        }
    }

    @objc func onCancel() {
        self.dismiss(animated: true, completion: nil)
    }
}

// MARK: - UIScrollViewDelegate
extension NotebookInfoViewController: UIScrollViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if let navController = navigationController as? BaseNavigationController {
            let isScrolled = scrollView.contentOffset.y > 0
            navController.setBlurredBackground(isScrolled)
            navigationController?.navigationBar.tintColor = isScrolled ? .label : .white
            statusBarStyle = isScrolled ? .darkContent : .lightContent
            setNeedsStatusBarAppearanceUpdate()
        }
    }
}
