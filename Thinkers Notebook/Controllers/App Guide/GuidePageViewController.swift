//
//  GuidePageViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/4/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import Kingfisher
import UIKit

class GuidePageViewController: BaseViewController {

    // MARK: - UI
    let scrollView = UIScrollView()
    let contentView = UIView()

    let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 10.0
        return stackView
    }()

    let buttonStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        return stackView
    }()

    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .title2, weight: .semibold)
        label.numberOfLines = 0
        return label
    }()

    let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        label.numberOfLines = 0
        return label
    }()

    lazy var actionButton: InsetsAwareButton = {
        let button = InsetsAwareButton()
        button.titleEdgeInsets = UIEdgeInsets(top: 10, left: 30, bottom: 10, right: 30)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .semibold)
        button.setTitle("", for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = .secondarySystemBackground
        button.layer.cornerRadius = 10
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(onActionButton), for: .touchUpInside)
        return button
    }()

    // MARK: - Private Properties
    private var item: GuideItem

    // MARK: - Initializers
    init(guideItem: GuideItem) {
        self.item = guideItem
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupScrollView()
        setupUI()
        populateData()
    }

    // MARK: - Private Properties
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

        view.backgroundColor = .systemBackground

        // Calculate correct hight based on total height of phone to make look good

        let screenHeight = UIScreen.main.bounds.size.height
        let imageHeight = screenHeight * 0.4

        contentView.addSubview(imageView)
        imageView.addConstraint(fromLeft: 20, toRight: 20)
        imageView.addConstraintHeight(Float(imageHeight))
        imageView.addConstraintFromTop(20)

        contentView.addSubview(stackView)
        stackView.addConstraintFromViewBottom(imageView, distance: 20)
        stackView.addConstraint(fromLeft: 20, toRight: 20)

        contentView.addSubview(buttonStackView)
        buttonStackView.addConstraintFromViewBottom(stackView, distance: 20)
        buttonStackView.addConstraintFromBottom(0)
        buttonStackView.addConstraint(fromLeft: 20, toRight: 20)

        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(descriptionLabel)
    }

    private func populateData() {
        
        imageView.image = item.image
        titleLabel.text = item.title
        descriptionLabel.text = item.text.reduce("", { (result, next) in
            if let result = result {
                if result == "" {
                    return result + next
                } else {
                    return result + "\n\n" + next
                }
            } else {
                return ""
            }
        })

        if item.buttonTitle != nil {
            buttonStackView.addArrangedSubview(actionButton)
            actionButton.titleLabel?.text = item.buttonTitle
            actionButton.setTitle(item.buttonTitle, for: .normal)
        }

        if let imageURL = item.imageURL {
            if let resource = URL(string: imageURL) {
                imageView.kf.setImage(with: resource, options: [.transition(ImageTransition.fade(0.3))])
            }
        }

        if let gifURL = item.gifURL, let url = URL(string: gifURL) {
            imageView.setGifFromURL(url)
        }

        if let gifName = item.gifName {
            do {
                let gif = try UIImage(gifName: gifName)
                imageView.setGifImage(gif, loopCount: 1)
            } catch let error {
                Logger.error(error)
                imageView.image = UIImage(named: "example_screenshot")
            }
        }

        // Handle custom actions
        if let action = item.customAction {
            switch action {
            case "enable_notifications":
                // Check if notificaiton permission
                DispatchQueue.global(qos: .userInteractive).async { [weak self] in
                    PermissionManager.shared.shouldPresentPushNotificationPermissionRequest { [weak self] shouldPresent in
                        DispatchQueue.main.async { [weak self] in
                            guard let self = self else { return }
                            if shouldPresent {
                                self.buttonStackView.addArrangedSubview(self.actionButton)
                                self.descriptionLabel.text?.append("\n\n\(self.item.customActionText ?? "Enable notifications to get alerted about new comments")")
                                self.actionButton.setTitle("Enable Notifications", for: .normal)
                            }
                        }
                    }
                }
            case "enable_location":
                if !PermissionManager.shared.isLocationEnabled {
                    self.buttonStackView.addArrangedSubview(self.actionButton)
                    descriptionLabel.text?.append("\n\n\(self.item.customActionText ?? "Please enable location settings to find your notes on the map")")
                    actionButton.setTitle("Enable Location", for: .normal)
                }
            case "data_sync":
                self.buttonStackView.addArrangedSubview(self.actionButton)
                DispatchQueue.global(qos: .userInteractive).async { [weak self] in
                    SubscriptionManager.isSubscribed { isSubscribed in
                        DispatchQueue.main.async { [weak self] in
                            if isSubscribed {
                                self?.actionButton.setTitle("View Data Sync Options", for: .normal)
                            } else {
                                self?.actionButton.setTitle("Become A Subscriber", for: .normal)
                            }
                        }
                    }
                }
            default: break
            }
        }

    }

    // MARK: - Handlers
    @objc func onActionButton() {
        if let urlString = item.buttonURL, let url = URL(string: urlString) {
            openWebURL(url)
        } else if let action = item.buttonAction {
            action()
        }

        if let customAction = item.customAction {
            switch customAction {
            case "enable_notifications":
                DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                    PermissionManager.shared.requestNotificationPermission { [weak self] _ in
                        DispatchQueue.main.async {[weak self] in
                            self?.navigationController?.popViewController(animated: true)
                        }
                    }
                }
            case "enable_location":
                PermissionManager.shared.requestLocationPermision()
            case "data_sync":
                SubscriptionManager.isSubscribed { [weak self] isSub in
                    guard let self = self else { return }
                    DispatchQueue.main.async { [weak self] in
                        guard let self = self else { return }
                        if isSub {
                            let url = "https://thkauth.web.app/main/settings?user=\(UserManager.userID)&key=6b9bacae85aa4437a779bef24ee67b91"
                            let webViewController = WebViewController(initialURL: url, title: "Data Sync")
                            self.show(webViewController, sender: nil)
                        } else {
                            let subscriptionViewController = SubscribeViewController(bannerMessaging: .dataSync)
                            subscriptionViewController.onPurchaseCompleted = { [weak self] success in
                                if success {
                                    self?.actionButton.setTitle("View Data Sync Options", for: .normal)
                                }
                            }
                            let navController = subscriptionViewController.withTransparentNavigationBar
                            navController.modalPresentationStyle = .fullScreen
                            self.show(navController, sender: nil)
                        }
                    }
                }
            default:
                break
            }
        }
    }
}
