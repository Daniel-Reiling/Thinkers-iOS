//
//  SubscribeViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 30/06/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import SafariServices
import Purchases

final class SubscribeViewController: BaseViewController {

    // MARK: - Types
    struct SubscribeItem {
        let title: String
        let descritpion: String?
        let package: Purchases.Package
    }

    struct BenefitItem {
        let title: String
        let descritpion: String
        let image: String
    }

    enum BannerMessaging {
        case standard
        case hitFreeNoteLimit
        case dataSync
    }

    // MARK: - UI
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let topImageView = CarouselView()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = Strings.Subscriptions.title
        label.font = UIFont.preferredFont(for: .largeTitle, weight: .bold)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let customMessegingLabel: UILabel = {
        let label = UILabel()
        label.text = "Start your 7 day free trial."
        label.font = UIFont.preferredFont(for: .title3, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Start your 7 day free trial."
        label.font = UIFont.preferredFont(for: .title3, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private lazy var restoreButton: SubscribeLoadingButton = {
        let button = SubscribeLoadingButton()
        button.setTitle("Restore", for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.titleLabel?.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        button.backgroundColor = .secondarySystemFill
        button.addConstraintHeight(50)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: #selector(onRestore), for: .touchUpInside)
        return button
    }()

    private let bottomLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 13)
        let attributedText = NSAttributedString(string: Strings.Subscriptions.bottomText).formatted(with: 13, foregroundColor: .label)
        label.attributedText = attributedText
        return label
    }()

    private let loadingIndicator = UIActivityIndicatorView()

    private let titleStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        return stackView
    }()

    private let subscriptionsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 30
        return stackView
    }()

    private let benefitsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 30
        return stackView
    }()

    // MARK: - Private Properties
    private var bannerMessaging: BannerMessaging = .standard

    private var packages: [Purchases.Package] = []
    let benefits = [
        BenefitItem(title: "Unlock all features",
                    descritpion: "Instant access to every feature in the app right now plus everything we add in future releases. (We've got plans ... )",
                    image: "lock.open.fill"
        ),
        BenefitItem(title: "Capture any type of note",
                    descritpion: "Easily and intuitively capture notebook pages, images, and whiteboards plus audio, video, and text notes.",
                    image: "camera.viewfinder"
        ),
        BenefitItem(title: "Automatic backups & storage",
                    descritpion: "We store your notes in our private cloud storage, and you can easily back up to your own cloud storage provider.",
                    image: "link.icloud.fill"
        ),
        BenefitItem(title: "Streamlined sharing & commenting",
                    descritpion: "Our revolutionary web-commenting system allows you to share and get feedback from anyone and on any device.",
                    image: "person.2.square.stack.fill"
        ),
        BenefitItem(title: "Smart search",
                    descritpion: "Locate notes quickly and accurately based on content (or even location) with our advanced smart search capability.",
                    image: "magnifyingglass.circle.fill"
        )
    ]

    // MARK: - Public Properties
    var onPurchaseCompleted: ((Bool) -> Void)?

    // MARK: - Initializers
    init(bannerMessaging: BannerMessaging? = nil) {
        self.bannerMessaging = bannerMessaging ?? .standard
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
        setupTopImageScroller()
        setupGestureRecognizer()
        setupCorrectMessaging()

        loadPackages()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationController?.navigationBar.isTranslucent = true
        navigationController?.navigationBar.tintColor = .white
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: Strings.Subscriptions.close,
                                                            style: .done,
                                                            target: self,
                                                            action: #selector(close))
    }

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.delegate = self
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 44, right: 0)
        contentView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
    }

    private func setupUI() {

        // ScrollView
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

        contentView.addSubview(topImageView)
        topImageView.addConstraint(fromLeft: 0, toRight: 0)
        topImageView.addConstraintFromTop(0)
        topImageView.addConstraintHeight(290)

        contentView.addSubview(titleStackView)
        titleStackView.addConstraintFromViewBottom(topImageView, distance: 30)
        titleStackView.addConstraint(fromLeft: 16, toRight: 16)

        contentView.addSubview(subscriptionsStackView)
        subscriptionsStackView.addConstraintFromViewBottom(titleStackView, distance: 40)
        subscriptionsStackView.addConstraint(fromLeft: 16, toRight: 16)

        contentView.addSubview(benefitsStackView)
        benefitsStackView.addConstraintFromViewBottom(subscriptionsStackView, distance: 40)
        benefitsStackView.addConstraint(fromLeft: 16, toRight: 16)

        contentView.addSubview(restoreButton)
        restoreButton.addConstraintFromViewBottom(benefitsStackView, distance: 30)
        restoreButton.addConstraintFromLeft(16, toRight: 16)

        contentView.addSubview(bottomLabel)
        bottomLabel.addConstraintFromViewBottom(restoreButton, distance: 30)
        bottomLabel.addConstraint(fromLeft: 16, toRight: 16)
        bottomLabel.addConstraintFromBottom(0)

        // Set up views

        view.backgroundColor = .systemBackground

        titleStackView.addArrangedSubview(titleLabel)
        titleStackView.addArrangedSubview(customMessegingLabel)
        titleStackView.addArrangedSubview(subtitleLabel)

        subscriptionsStackView.addArrangedSubview(loadingIndicator)
        loadingIndicator.startAnimating()

        benefits.forEach {
            benefitsStackView.addArrangedSubview(
                SubscribeBenefitsView(title: $0.title, description: $0.descritpion, assetName: $0.image)
            )
        }
    }

    private func setupTopImageScroller() {
        topImageView.slides = [
            SlideView(image: Asset.headerImage.image)
        ]
        topImageView.start(with: 3.5)
    }

    private func setupCorrectMessaging() {
        switch bannerMessaging {
        case .hitFreeNoteLimit:
            titleLabel.text = "Unlock all features"
            customMessegingLabel.text = "You've reached your limit of free captures."
        default: // Standard messaging
            titleLabel.text = "Unlock all features"
            customMessegingLabel.isHidden = true
        }
    }

    private func loadPackages() {
        SubscriptionManager.currentSubscriptionPackages { [weak self] (result) in
            guard let self = self else { return }

            switch result {
            case .failure(let error):
                Logger.log(level: .warn, "Could not get subscription packages due to reason: \(error.localizedDescription)")
            case .success(let packages):
                self.packages = packages
                DispatchQueue.main.async { [weak self] in
                    self?.packagesUpdated()
                }
            }
        }
    }

    private func packagesUpdated() {

        loadingIndicator.stopAnimating()
        subscriptionsStackView.removeArrangedSubview(loadingIndicator)

        for package in packages {

            let highlighted = package.packageType == .annual

            let option = SubscribeOptionView(title: package.product.localizedTitle, description: package.product.localizedDescription, isHighlighted: highlighted)

            option.onButtonClick = { [weak self] (title) in
                guard let self = self else { return }
                self.purchasePackageWithTitle(title)
            }

            subscriptionsStackView.addArrangedSubview(option)
        }
    }

    // MARK: - Handling Purchasing
    private func purchasePackageWithTitle(_ title: String) {
        if let packageToPurchase = packages.first(where: { $0.product.localizedTitle == title }) {
            SubscriptionManager.purchasePackage(packageToPurchase) { [weak self] error in

                guard let self = self else { return }

                if let error = error {

                    // Make sure the spinning stops in the buttons
                    for view in self.subscriptionsStackView.arrangedSubviews {
                        if let subscribeOptionView = view as? SubscribeOptionView {
                            subscribeOptionView.button.hideLoading()
                        }
                    }

                    if error as? SubscriptionManager.SubscriptionError == SubscriptionManager.SubscriptionError.userCancelledSubscriptionProcess {
                        // Don't do anything
                        Logger.log(level: .event, "User cancelled subscription process.")
                    } else {
                        // Show the user the problem
                        Logger.log(level: .warn, "Error in subscription process: \(error.localizedDescription)")
                        ErrorManager.shared.displayError(from: self, error: error, title: "Error", message: "There was a problem completing the purchase. ")
                    }

                    return
                }

                Logger.log(level: .info, "Subscription successful.")
                UserManager.syncUserSettings()
                self.purchaseSuccessful()
            }
        }
    }

    private func purchaseSuccessful() {

        // Make sure the spinning stops in the buttons
        for view in self.subscriptionsStackView.arrangedSubviews {
            if let subscribeOptionView = view as? SubscribeOptionView {
                subscribeOptionView.button.hideLoading()
            }
        }

        let alertController = UIAlertController(title: "Thank You!", message: "Your account is upgraded to THINKERS+", preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak self] _ in
            guard let self = self else { return }
            self.dismiss(animated: true, completion: nil)
            self.onPurchaseCompleted?(true)
        }))
        present(alertController, animated: true, completion: nil)
    }

    // MARK: - Link Handling
    private func setupGestureRecognizer() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTap(gesture:)))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func selected(link: String) {
        switch link {
        case Strings.Subscriptions.termsOfUse:
            guard let url = URL(string: GlobalConstants.Links.termsOfService) else { return }
            openWebURL(url)
        case Strings.Subscriptions.privacyPolicy:
            guard let url = URL(string: GlobalConstants.Links.privacyPolicy) else { return }
            openWebURL(url)
        default:
            print("Selected \(link)")
        }
    }

    // MARK: - Handlers
    @objc private func didTap(gesture: UITapGestureRecognizer) {
        let text = Strings.Subscriptions.bottomText
        let location = gesture.didTapAttributedTextInLabel(label: bottomLabel)
        for link in text.links {
            let range = (text as NSString).range(of: link)
            if NSLocationInRange(location, range) {
                selected(link: link)
                break
            }
        }
    }
    
    @objc private func close() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func onRestore() {
        restoreButton.showLoading()

        SubscriptionManager.restorePurchase { [weak self] error in

            guard let self = self else { return }

            self.restoreButton.hideLoading()

            if let error = error {
                Logger.log(level: .error, "Error restoring purchases: \(error.localizedDescription)")
                return
            }

            Logger.log(level: .info, "Succssesfully restored purcheases.")

            // Check if the user has the entitielment maybe?
        }
    }
}

// MARK: - UIScrollViewDelegate
extension SubscribeViewController: UIScrollViewDelegate {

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

// MARK: - UITapGestureRecognizer
private extension UITapGestureRecognizer {
    func didTapAttributedTextInLabel(label: UILabel) -> Int {
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: .zero)
        let textStorage = NSTextStorage(attributedString: label.attributedText!)
        
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)
        
        textContainer.lineFragmentPadding = 0
        textContainer.lineBreakMode = label.lineBreakMode
        textContainer.maximumNumberOfLines = label.numberOfLines
        textContainer.size = label.bounds.size
        
        let locationOfTouchInLabel = location(in: label)
        let indexOfCharacter = layoutManager.characterIndex(for: locationOfTouchInLabel, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
        
        return indexOfCharacter
    }
}
