//
//  FolderHeaderView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 21/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

protocol FolderHeaderViewDelegate: AnyObject {
    func folderHeaderView(_ folderHeaderView: FolderHeaderView, didChangeSharedState isShared: Bool)
    func folderHeaderViewDidSelectSharedLink(_ folderHeaderView: FolderHeaderView)
}

final class FolderHeaderView: UIView {

    // MARK: - UI
    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .systemGray
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    private let backgroundOverlay: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        return view
    }()

    private let topSpacer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    private let heightSpacer: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.text = "Name"
        label.font = UIFont.preferredFont(for: .largeTitle, weight: .bold)
        label.textColor = .white
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "Description"
        label.font = UIFont.preferredFont(for: .body, weight: .regular)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()

    lazy var sharedSwitch: SharedSwitch = {
        let sharedSwitch = SharedSwitch(blurred: true)
        sharedSwitch.onValueChanged = { [weak self] _ in self?.onSharedStateChanged() }
        return sharedSwitch
    }()

    private lazy var shareableLinkButton: ShareableLinkButton = {
        let button = ShareableLinkButton()
        button.setInsets(forContentPadding: UIEdgeInsets(top: 4, left: 10, bottom: 4, right: 10), imageTitlePadding: 0.0)
        button.setTitle("Shareable Link", for: .normal)
        button.tintColor = .white
        button.titleLabel?.font = UIFont.preferredFont(for: .footnote, weight: .regular)
        button.addTarget(self, action: #selector(onSharedLinkSelect), for: .touchUpInside)
        return button
    }()

    private let searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        return searchBar
    }()

    private let sortingView: CollectionViewOptionsView = {
        let view = CollectionViewOptionsView(shouldBlurBackground: false)
        return view
    }()

    // MARK: - Private Properties
    private var topSpace: CGFloat = 0 {
        didSet {
            topSpaceHeightConstraint?.constant = topSpace
        }
    }

    private var heightSpace: CGFloat = 0 {
        didSet {
            heightSpaceHeightConstraint?.constant = heightSpace
        }
    }

    private var topSpaceHeightConstraint: NSLayoutConstraint?
    private var heightSpaceHeightConstraint: NSLayoutConstraint?

    private var insetForCollectionView: CGFloat = 0

    // MARK: - Public Properties
    weak var delegate: FolderHeaderViewDelegate?
    var onInsetUpdate: ((CGFloat) -> Void)?
    var blurAnimator: UIViewPropertyAnimator?

    // MARK: - UIView
    override init(frame: CGRect) {
        super.init(frame: frame)

        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        blurAnimator?.stopAnimation(true)
        blurAnimator?.finishAnimation(at: .current)
        blurAnimator = nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        backgroundImageView.frame = bounds
        backgroundOverlay.frame = backgroundImageView.bounds
        checkOffset()
    }

    // MARK: - Public Methods
    func setTopSpace(_ topSpace: CGFloat) {
        self.topSpace = topSpace
    }

    func setHeightSpace(_ heightSpace: CGFloat) {
        self.heightSpace = heightSpace
    }

    func configure(withFolder folder: ThinkersFolder) {

        nameLabel.text = folder.name
        descriptionLabel.text = folder.description
        sharedSwitch.setOn(folder.isShared, animated: false)

        if let noteURL = ThinkersURL.sharableFolderURL(folderID: folder.documentID) {
            shareableLinkButton.titleLabel?.text = noteURL.absoluteString
            shareableLinkButton.setTitle(noteURL.absoluteString, for: .normal)
            shareableLinkButton.isHidden = !folder.isShared
        }

        // Check if the folder has a short link
        if let shortLink = folder.shortLink {
            shareableLinkButton.titleLabel?.text = shortLink
            shareableLinkButton.setTitle(shortLink, for: .normal)
            shareableLinkButton.isHidden = !folder.isShared
        } else {

            // No short link, attempt to generate one
            ThinkersURL.shortLinkForFolder(folder) { [weak self] (result) in
                guard let self = self else { return }

                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could not generate short link for folder \(folder.documentID) with error: \(error.localizedDescription)")
                case .success(let shortURL):
                    self.shareableLinkButton.titleLabel?.text = shortURL.absoluteString
                    self.shareableLinkButton.setTitle(shortURL.absoluteString, for: .normal)
                    Server.update.updateShortLink(folderID: folder.documentID, toValue: shortURL.absoluteString)
                }
            }
        }

        // Background
        if let backgroundImageURLString = folder.backgroundImageURL, let url = URL(string: backgroundImageURLString) {
            backgroundImageView.kf.setImage(with: url)
            backgroundOverlay.isHidden = false
            sharedSwitch.setBlurred(true)
            shareableLinkButton.setBlurred(true)
        } else if let color = folder.backgroundColor?.uiColor() {
            backgroundImageView.image = nil
            backgroundOverlay.isHidden = true
            backgroundImageView.backgroundColor = color
            sharedSwitch.setBlurred(false)
            shareableLinkButton.setBlurred(false)
        }

        checkOffset()
    }

    func configureForMainFolder() {
        nameLabel.text = GlobalConstants.MainFolderInformation.name
        descriptionLabel.text = GlobalConstants.MainFolderInformation.description
        sharedSwitch.isHidden = true
        shareableLinkButton.isHidden = true
        backgroundImageView.image = nil
        backgroundOverlay.isHidden = true
        backgroundImageView.backgroundColor = FolderColor.mainFolderColor

        checkOffset()
    }

    // MARK: - Private Methods
    private func setupUI() {

        addSubview(backgroundImageView)
        backgroundImageView.addSubview(backgroundOverlay)

        addSubview(topSpacer)
        topSpaceHeightConstraint = topSpacer.addConstraintHeight(0)
        topSpacer.addConstraint(fromLeft: 0, toRight: 0)
        topSpacer.addConstraintFromTop(0)

        addSubview(heightSpacer)
        heightSpacer.addConstraintFromViewBottom(topSpacer, distance: 0)
        heightSpacer.addConstraint(fromLeft: 0, toRight: 0)
        heightSpaceHeightConstraint = heightSpacer.addConstraintHeight(0)

        let titleStackView = UIStackView(arrangedSubviews: [nameLabel, sharedSwitch])
        titleStackView.axis = .horizontal
        titleStackView.distribution = .equalSpacing
        titleStackView.alignment = .center

        sharedSwitch.addConstraintHeight(25)
        sharedSwitch.addConstraintWidth(48)

        addSubview(titleStackView)
        titleStackView.addConstraintFromViewBottom(heightSpacer, distance: 16)
        titleStackView.addConstraint(fromLeft: 16, toRight: 16)

        let mainStackView = UIStackView(arrangedSubviews: [shareableLinkButton, descriptionLabel])
        mainStackView.axis = .vertical
        mainStackView.alignment = .leading
        mainStackView.spacing = 16

        addSubview(mainStackView)
        mainStackView.addConstraintFromViewBottom(titleStackView, distance: 16)
        mainStackView.addConstraint(fromLeft: 16, toRight: 16)
        mainStackView.addConstraintFromBottom(16)
    }

    func checkOffset() {
        // Figure out content inset for folder collection view
        if let heightConstant = heightSpaceHeightConstraint?.constant {
            let topInset = bounds.height - heightConstant

            // If different, update content inset for collection View
            if topInset != insetForCollectionView {
                insetForCollectionView = topInset
                onInsetUpdate?(topInset)
            }
        }
    }

    // MARK: - Handlers
    @objc func onSharedStateChanged() {
        delegate?.folderHeaderView(self, didChangeSharedState: sharedSwitch.isOn)
    }

    @objc func onSharedLinkSelect() {
        delegate?.folderHeaderViewDidSelectSharedLink(self)
    }
}
