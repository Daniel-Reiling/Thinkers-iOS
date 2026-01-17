//
//  NoteViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import AVKit
import SafariServices
import SwiftKeychainWrapper
import SwiftUI
import FirebaseFirestore

class NoteViewController: BaseViewController, ShareableNote {

    // MARK: - UI
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        return stackView
    }()

    private lazy var navigationBarBlurredBackground: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blur)

        let bottomSeparator = UIView()
        bottomSeparator.backgroundColor = .separator
        blurView.contentView.addSubview(bottomSeparator)
        bottomSeparator.addConstraintFromLeft(0, toRight: 0)
        bottomSeparator.addConstraintFromBottom(0)
        bottomSeparator.addConstraintHeight(0.25)

        return blurView
    }()

    private lazy var sharedSwitch = SharedSwitch(blurred: false)
    private weak var commentsToolbarButton: UIButton?

    private let headerView = NoteHeaderView()
    private let lastChangeView = NoteLastChangeView()
    private let locationView = NoteLocationView()
    private let linkView = NoteLinkView()
    private let descriptionView = NoteDescriptionView()
    private let tagsView = NoteTagsView(tagType: .user)
    private let systemTagsView = NoteTagsView(tagType: .system)

    private let transcriptionSeparator = NoteSeparatorView(spacing: 20)
    private let transcribedTextToggleView = TranscribedTextToggleView()
    private let transcriptionTextView = TranscriptionTextView()

    private lazy var imageContentView = NoteImageContentView()
    private lazy var videoContentView = NoteVideoContentView()
    private lazy var audioContentView = NoteAudioContentView()
    private lazy var textContentView = NoteTextContentView()

    private var listeners: [ListenerRegistration] = []

    // MARK: - Public Properties
    var commentToShow: ThinkersComment?

    // MARK: - Private Properties
    private var note: ThinkersNote!
    private var commentCount: Int = 0 {
        didSet {
            let newTitle = (commentCount > 0) ? "Comments (\(commentCount))" : "Comments"
            commentsToolbarButton?.titleLabel?.text = newTitle
            commentsToolbarButton?.setTitle(newTitle, for: .normal)
            commentsToolbarButton?.sizeToFit()
        }
    }
    private var observerRegistrations: [ObserverRegistration] = []
    private var shouldAnimateNavbar = false
    private var transcriptionExpanded = false

    // MARK: - Initializers
    init(note: ThinkersNote) {
        self.note = note
        super.init(nibName: nil, bundle: nil)
        hidesBottomBarWhenPushed = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        listeners.forEach({ $0.remove() })
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupScrollView()
        setupUI()
        setupToolbar()
        updateUI()
        loadNote()
        loadComments()
        checkIfShowingComment()

        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillHideNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController?.navigationBar.tintColor = .systemOrange
        runCalculationsForBlurredNavigationBar()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        shouldAnimateNavbar = true
        Server.update.touchNote(note.documentID)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        shouldAnimateNavbar = false

        if isMovingFromParent {
            ReviewManager.shared.checkForDisplayingReview()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        var height = view.safeAreaInsets.top
        if let navBarTop = navigationController?.navigationBar.frame.origin.y,
           let navBarHeight = navigationController?.navigationBar.frame.height {
            height = navBarTop + navBarHeight
        }

        navigationBarBlurredBackground.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: height)
    }

    // MARK: - Private Methods
    private func setupNavbar() {

        let clearAppearance = UINavigationBarAppearance()
        clearAppearance.configureWithTransparentBackground()
        navigationItem.standardAppearance = clearAppearance

        sharedSwitch.setOn(note.isShared, animated: false)
        sharedSwitch.onValueChanged = { [weak self] _ in
            self?.onSharedStatusChanged()
        }
        let switchBarButtonItem = UIBarButtonItem(customView: sharedSwitch)

        let constraints = sharedSwitch.addConstraintWidth(48, height: 25) ?? []
        NSLayoutConstraint.activate(constraints)

        if #available(iOS 14.0, *) {
            let menuButton = UIBarButtonItem(title: nil, image: UIImage(systemName: "ellipsis.circle"), menu: editingMenu())
            navigationItem.rightBarButtonItems = [menuButton, switchBarButtonItem]
        } else {
            let deleteBarButtonItem = UIBarButtonItem(barButtonSystemItem: .trash, target: self, action: #selector(onDelete))
            let composeBarButtonItem = UIBarButtonItem(barButtonSystemItem: .compose, target: self, action: #selector(onEdit))
            navigationItem.rightBarButtonItems = [deleteBarButtonItem, composeBarButtonItem, switchBarButtonItem]
        }
    }

    private func setupToolbar() {

        let spaceToolbarItem = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)

        let commentsButton = UIButton(type: .system)
        commentsButton.addTarget(self, action: #selector(onComments), for: .touchUpInside)
        commentsButton.setImage(UIImage(systemSymbol: .textBubble), for: .normal)
        commentsButton.setTitle(Strings.Note.comments, for: .normal)
        commentsButton.setTitleColor(.primaryColor, for: .normal)
        commentsButton.setInsets(forContentPadding: UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0), imageTitlePadding: 10.0)
        commentsButton.tintColor = .primaryColor
        commentsButton.sizeToFit()

        // Save reference for updating
        self.commentsToolbarButton = commentsButton

        let commentsToolbarItem = UIBarButtonItem(customView: commentsButton)

        let shareButton = UIButton(type: .system)
        shareButton.addTarget(self, action: #selector(onShare), for: .touchUpInside)
        shareButton.setImage(UIImage(systemSymbol: .squareAndArrowUp), for: .normal)
        shareButton.setTitle(Strings.Note.share, for: .normal)
        shareButton.setTitleColor(.primaryColor, for: .normal)
        shareButton.setInsets(forContentPadding: UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0), imageTitlePadding: 10.0)
        shareButton.tintColor = .primaryColor
        shareButton.sizeToFit()
        let shareToolbarItem = UIBarButtonItem(customView: shareButton)

        let items = [commentsToolbarItem, spaceToolbarItem, shareToolbarItem]
        setToolbarItems(items)
    }

    private func setupScrollView() {
        scrollView.alwaysBounceVertical = true
        scrollView.contentInsetAdjustmentBehavior = .automatic
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.contentInset.bottom = view.safeAreaInsets.bottom + 60.0 + 20.0
        scrollView.delegate = self
        scrollView.keyboardDismissMode = .interactive

        contentView.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupUI() {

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
        mainStackView.addConstraintFill()

        // Add views to stackview
        mainStackView.addArrangedSubview(headerView)
        mainStackView.addArrangedSubview(lastChangeView)
        mainStackView.addArrangedSubview(locationView)
        mainStackView.addArrangedSubview(linkView)
        mainStackView.addArrangedSubview(descriptionView)

        switch note.noteType {
        case .thinkersNote, .photoNote, .documentNote, .whiteboardNote:
            mainStackView.addArrangedSubview(imageContentView)
        case .videoNote:
            mainStackView.addArrangedSubview(videoContentView)
        case .audioNote:
            mainStackView.addArrangedSubview(audioContentView)
        case .textNote:
            mainStackView.addArrangedSubview(NoteSeparatorView())
            mainStackView.addArrangedSubview(textContentView)
        }

        mainStackView.addArrangedSubview(tagsView)
        mainStackView.addArrangedSubview(systemTagsView)

        mainStackView.addArrangedSubview(transcriptionSeparator)
        mainStackView.addArrangedSubview(transcribedTextToggleView)
        mainStackView.addArrangedSubview(transcriptionTextView)

        transcriptionSeparator.isHidden = true
        transcribedTextToggleView.isHidden = true
        transcriptionTextView.isHidden = true

        view.addSubview(navigationBarBlurredBackground)
        
        // Add touch target to transcription text view to open edit screen
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(openTranscriptionEditScreen))
        transcriptionTextView.addGestureRecognizer(tapGestureRecognizer)
    }

    private func editingMenu() -> UIMenu {
        UIMenu(title: "", children: [
            UIMenu(title: "", options: .displayInline, children: [
                UIAction(title: "Edit Note", image: UIImage(systemName: "square.and.arrow.up"), handler: { [weak self] _ in self?.onEdit() })
            ]),
            UIMenu(title: "", image: nil, options: .displayInline, children: [
                UIAction(title: "Delete Note", image: UIImage(systemName: "trash"), attributes: .destructive, handler: { [weak self] _ in self?.onDelete() })
            ])
        ])
    }

    private func loadNote() {
        listeners.append(
            Firestore.firestore()
                .collection(FirebaseKeys.Collections.notes)
                .document(note.documentID)
                .addSnapshotListener({ [weak self] documentQuery, error in

                    if let error = error {
                        Logger.log(level: .error, "Could not load note due to error: \(error.localizedDescription)")
                        return
                    }

                    guard let note = FirestoreDecoder.noteFrom(documentSnapshot: documentQuery) else { return }

                    DispatchQueue.main.async { [weak self] in
                        self?.note = note
                        self?.updateUI(animated: true)
                    }
                })
        )
    }

    private func loadComments() {
        cancellables.append(
            Server.mainViewModel.$comments.sink(receiveValue: { [weak self] comments in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.commentCount = comments.filter({ $0.noteUserID == self.note.documentID }).count
                }
            })
        )
    }

    private func updateUI(animated: Bool = false) {

        // Shared Switch
        sharedSwitch.setOn(note.isShared, animated: false)

        // Title
        headerView.configure(with: note.name) { [weak self] textView in
            guard let self = self else { return }
            guard let text = textView.text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return }

            // Check for empty string
            if text == "" {
                textView.text = self.note.name
                return
            }

            // Update note name
            guard var updatedNote = self.note else { return }
            updatedNote.name = text
            Server.update.updateNote(updatedNote)
        }

        // Last Change
        lastChangeView.configure(withNote: note)

        // Location
        if let location = note.location {
            locationView.isHidden = false
            locationView.configure(withThinkersLocation: location)
        } else {
            locationView.isHidden = true
        }

        // Shareable Link
        if animated {
            linkView.setHiddenAnimated(hidden: !note.isShared,
                                       stackView: mainStackView)
        } else {
            linkView.isHidden = !note.isShared
        }
        
        linkView.linkButtonHandler = { [weak self] in self?.openNoteURL() }

        if let url = note.shareableURL {
            linkView.linkButton.titleLabel?.text = url.absoluteString
            linkView.linkButton.setTitle(url.absoluteString, for: .normal)
        }

        if let shortLink = note.shortLink {
            linkView.linkButton.titleLabel?.text = shortLink
            linkView.linkButton.setTitle(shortLink, for: .normal)
        } else {

            // Try generating a new short url
            ThinkersURL.shortLinkForNote(note) { [weak self] (result) in
                guard let self = self else { return }
                switch result {
                case .failure(let error):
                    Logger.log(level: .warn, "Could not generate short link for note \(self.note.documentID) with error: \(error.localizedDescription)")
                case .success(let shortURL):
                    self.linkView.linkButton.setTitle(shortURL.absoluteString, for: .normal)
                    Server.update.updateShortLink(noteID: self.note.documentID, toValue: shortURL.absoluteString)
                }
            }
        }

        // Description
        descriptionView.configure(with: note.description) { [weak self] textView in
            guard let self = self else { return }
            guard let text = textView.text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
            guard var updatedNote = self.note else { return }
            updatedNote.description = text
            Server.update.updateNote(updatedNote)
        }

        // Content
        switch note.noteType {
        case .thinkersNote, .photoNote, .documentNote, .whiteboardNote:
            let imagePaths: [String] = note.imagePaths()?.map({ $0.0 }) ?? []
            imageContentView.configureWithImagePaths(imagePaths)
            imageContentView.onImageTap = { [weak self] _ in self?.openContentEditor() }
        case .audioNote:
            if let audioClipName = (self.note.content as? AudioNoteContent)?.audio.audio {
                audioContentView.configure(audioClipName: audioClipName)
            }
            audioContentView.cropButtonSelected = { [weak self] url in
                let cropVC = CropAudioViewController(with: url)
                cropVC.delegate = self
                self?.present(cropVC.withTransparentNavigationBar, animated: true, completion: nil)
            }
        case .videoNote:
            videoContentView.configure(withThumbnailName: note.imageThumbnailPath)
            videoContentView.onImageTap = { [weak self] in self?.openContentEditor() }
        case .textNote:
            textContentView.configure(withText: note.htmlText())
            textContentView.onTextChanged = { [weak self] newText in
                self?.updateTextNote(withHTML: newText)
            }
        }

        // Tags
        tagsView.isHidden = (note.tags.count <= 0)
        tagsView.configure(withTags: note.tags)
        tagsView.delegate = self

        // System Tags
        systemTagsView.isHidden = (note.systemTags.count <= 0)
        systemTagsView.configure(withTags: note.systemTags)
        systemTagsView.delegate = self

        switch note.noteType {
        case .thinkersNote:
            if note.containsTranscription {
                transcriptionSeparator.isHidden = false
                transcribedTextToggleView.isHidden = false
                transcribedTextToggleView.setIsExpanded(transcriptionExpanded)

                transcribedTextToggleView.onToggled = { [weak self] in
                    self?.transcriptionExpanded.toggle()
                    self?.updateUI()
                }

                transcriptionTextView.isHidden = !transcriptionExpanded
                transcriptionTextView.configure(withNote: note)
            }
        case .audioNote, .videoNote, .documentNote, .whiteboardNote:

            let mlToggle = KeychainWrapper.standard.bool(forKey: GlobalConstants.Keychain.machineLearningEnabled) ?? true
            let showTranscrition = mlToggle || note.containsTranscription

            if showTranscrition {
                transcriptionSeparator.isHidden = false
                transcribedTextToggleView.isHidden = false
                transcribedTextToggleView.setIsExpanded(transcriptionExpanded)

                transcribedTextToggleView.onToggled = { [weak self] in
                    self?.transcriptionExpanded.toggle()
                    self?.updateUI()
                }

                transcriptionTextView.isHidden = !transcriptionExpanded
                transcriptionTextView.configure(withNote: note)
            }
        default:
            transcriptionSeparator.isHidden = true
            transcriptionTextView.isHidden = true
            transcribedTextToggleView.isHidden = true
        }
    }

    private func checkIfShowingComment() {
        if commentToShow != nil {
            onComments()
        }
    }

    private func openContentEditor() {
        switch note.noteType {
        case .thinkersNote, .photoNote, .documentNote, .whiteboardNote:
            guard let note = note else { return }
            let imageEditingViewController = ImageEditingViewController(note: note).withBaseNavigationController
            imageEditingViewController.modalPresentationStyle = .fullScreen
            present(imageEditingViewController, animated: true, completion: nil)
        case .audioNote:
            break
        case .videoNote:
            // Open video player with video path
            guard let videoContent = note.content as? VideoNoteContent else { return }
            VideoTools.getVideoClipNamed(videoContent.video.video, completion: { [weak self] (result) in
                guard let self = self else { return }
                switch result {
                case .failure(let error):
                    Logger.log(level: .error, error.localizedDescription)
                case .success(let url):
                    DispatchQueue.main.async { [weak self] in
                        guard let self = self else { return }
                        let player = AVPlayer(url: url)
                        let videoViewController = AVPlayerViewController()
                        videoViewController.player = player
                        self.present(videoViewController, animated: true) { videoViewController.player?.play() }
                    }
                }
            })
        case .textNote:
            break
        }
    }

    private func openNoteURL() {
        guard let url = note.shareableURL else {
            Logger.log(level: .warn, "Could not open sharable link for note \(note.documentID)")
            return
        }
        Logger.event(.sharingShareableLinkedTapped)
        openWebURL(url)
    }

    private func shareNoteURL() {
        Logger.event(.sharingNoteShareInitiated)
        share(note)
    }

    private func deleteNote() {
        guard let note = note else { return }
        observerRegistrations.forEach({ $0.remove() })
        Server.update.removeNote(note)
        navigationController?.popViewController(animated: true)
    }

    private func updateTextNote(withHTML text: String) {
        Server.update.updateHTMLForTextNote(noteID: note.documentID, toValue: text)
    }
    
    @objc private func openTranscriptionEditScreen() {
        let editTextView = EditTextView(note: note, onDismiss: { [weak self] in
            self?.presentedViewController?.dismiss(animated: true, completion: nil)
        })
        let editController = UIHostingController(rootView: editTextView)
        self.present(editController, animated: true, completion: nil)
    }

    // MARK: - Handlers
    @objc func onSharedStatusChanged() {
        let newValue = sharedSwitch.isOn
        Server.update.setNoteIsShared(noteID: note.documentID, toValue: newValue)
    }

    @objc func onDelete() {
        let alertController = UIAlertController(title: Strings.Note.delete, message: Strings.Note.deleteNoteConfirmation, preferredStyle: .actionSheet)
        let cancelAction = UIAlertAction(title: Strings.Note.cancel, style: .cancel, handler: nil)
        let deleteAction = UIAlertAction(title: Strings.Note.delete, style: .destructive) { [weak self] _ in self?.deleteNote() }
        alertController.addActions(actions: [cancelAction, deleteAction])
        present(alertController, animated: true, completion: nil)
    }

    @objc func onEdit() {
        let noteEditViewController = NoteEditTableViewController(noteToEdit: note)
        let baseNavController = BaseNavigationController(rootViewController: noteEditViewController)
        present(baseNavController, animated: true, completion: nil)
    }

    @objc func onComments() {
        let noteCommnetsViewController = CommentViewController(note: note).withTransparentNavigationBar
        noteCommnetsViewController.modalPresentationStyle = .fullScreen
        present(noteCommnetsViewController, animated: true, completion: nil)
    }

    @objc func onShare() {
        if note.isShared {
            shareNoteURL()
        } else {
            let alertController = UIAlertController(title: Strings.Note.share, message: Strings.Note.changeToPublicConfirmation, preferredStyle: .actionSheet)
            let cancelAction = UIAlertAction(title: Strings.Note.cancel, style: .cancel, handler: nil)
            let deleteAction = UIAlertAction(title: Strings.Note.makePublic, style: .default) { [weak self] _ in
                guard let self = self else { return }
                Server.update.setNoteIsShared(noteID: self.note.documentID, toValue: true)
                self.shareNoteURL()
            }
            alertController.addActions(actions: [cancelAction, deleteAction])
            present(alertController, animated: true, completion: nil)
        }
    }

    @objc func adjustForKeyboard(notification: Notification) {

        guard let keyboardValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }

        let keyboardScreenEndFrame = keyboardValue.cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)

        if notification.name == UIResponder.keyboardWillHideNotification {
            scrollView.contentInset = .zero
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height - view.safeAreaInsets.bottom, right: 0)
        }

        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
}

// MARK: - NoteTagsViewDelegate
extension NoteViewController: NoteTagsViewDelegate {

    func didSelectTag(_ tag: String) {

        guard let searchToken = KeychainWrapper.standard.string(forKey: GlobalConstants.Keychain.algoliaToken(with: UserManager.userID)) else { return }

        let searchController = StandaloneSearchResultsController(tags: [tag], searchToken: searchToken)

        searchController.onNoteSelection = { [weak self] controller, newNote in
            guard let self = self else { return }
            guard let newNote = newNote else { return }
            controller.dismiss(animated: true, completion: nil)
            guard newNote.documentID != self.note.documentID else { return }
            let noteViewController = NoteViewController(note: newNote)
            self.show(noteViewController, sender: nil)
        }

        let navigationController = UINavigationController(rootViewController: searchController)
        present(navigationController, animated: true)
    }
}

// MARK: - CropAudioViewControllerDelegate
extension NoteViewController: CropAudioViewControllerDelegate {

    func cropAudioViewControllerDidCrop(item url: URL) {
        #warning("Need to crop file and upload new file to Firebase Storage.")
        // Upload cropped file to firebase storage
    }

    func cropAudioViewControllerDidFinish(with error: Error) {
        Logger.log(level: .warn, "CropAudioViewController did fishish with error: \(error.localizedDescription)")
    }
}

// MARK: - UIScrollViewDelegate
extension NoteViewController: UIScrollViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        runCalculationsForBlurredNavigationBar()
    }

    func runCalculationsForBlurredNavigationBar() {
        let safeAreaInsetY = scrollView.safeAreaInsets.top
        let contentInsetY = scrollView.contentInset.top
        let adjustedContentOffsetY = scrollView.contentOffset.y + safeAreaInsetY + contentInsetY
        let isScrolled = adjustedContentOffsetY > 5
        navigationBarBlurredBackground.isHidden = !isScrolled
    }
}
