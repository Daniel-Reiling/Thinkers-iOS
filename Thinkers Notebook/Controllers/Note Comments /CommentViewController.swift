//
//  Base.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/31/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import FirebaseFirestore
import MessageInputBar

class CommentViewController: BaseViewController {

    // MARK: - Types
    enum Section {
        case main
    }

    enum CommentPlacement {
        case topLevel
        case subComment
        case lastSubcomment
    }

    enum Cell: Hashable {
        case infoLabel
        case imageContent
        case comment(comment: ThinkersComment)
    }

    // MARK: - UI
    private var tableView: UITableView!
    private let commentInputBar: CommentInputBar = {
        let inputBar = CommentInputBar()
        inputBar.inputTextView.placeholder = "Add comment..."
        return inputBar
    }()

    override var inputAccessoryView: UIView? {
        return commentInputBar
    }

    override var canBecomeFirstResponder: Bool {
        return true
    }

    // MARK: - Private Properties
    private var note: ThinkersNote
    private var comments: [ThinkersComment] = [] {
        didSet {
            navigationItem.title = "\(comments.count) Comments"
        }
    }

    private var dataSource: UITableViewDiffableDataSource<Section, Cell>!
    private var commentsListener: ListenerRegistration?

    private var replyingComment: ThinkersComment?
    private var editingAnnotation: CommentImageAnnoation?

    // MARK: - Inititalizers
    init(note: ThinkersNote) {
        self.note = note
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        commentInputBar.delegate = self

        setupNavbar()
        setupTableView()
        setupUI()
        configureDataSource()
        updateUI()
        loadComments()

        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillHideNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)

        commentInputBar.onCancel = { [weak self] in
            self?.cancelActions()
        }
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = "\(comments.count) Comments"

        let closeButton = UIBarButtonItem(title: "Close", style: .done, target: self, action: #selector(onClose))
        navigationItem.leftBarButtonItem = closeButton

        navigationController?.navigationBar.barTintColor = .systemBackground
        navigationController?.navigationBar.backgroundColor = .systemBackground
        navigationController?.navigationBar.isTranslucent = false
    }

    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.tableFooterView = UIView()
        tableView.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 100, right: 0)
        tableView.keyboardDismissMode = .interactive

        tableView.register(cellType: InfoLabelTableViewCell.self)
        tableView.register(cellType: ImageContentTableViewCell.self)
        tableView.register(cellType: CommentTableViewCell.self)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(tableView)
        tableView.addConstraintFromBottomSafeArea()
        tableView.addConstraintFromTopSafeArea()
        tableView.addConstraint(fromLeft: 0, toRight: 0)
    }

    private func loadComments() {
        commentsListener = Firestore.firestore().collection(FirebaseKeys.Collections.comments)
            .whereField("note_id", isEqualTo: note.documentID)
            .addSnapshotListener({ [weak self] (snapshot, _) in
                guard let self = self else { return }
                guard let snapshot = snapshot else { return }
                let comments = snapshot.documents.compactMap { (document) -> ThinkersComment? in
                    return ThinkersComment.decode(fromDict: document.data(), documentID: document.documentID)
                }
                guard !self.comments.containsSameElements(as: comments) else { return }
                DispatchQueue.main.async {
                    self.comments = comments
                    self.updateUI()
                }
            })
    }

    private func replyTo(comment: ThinkersComment?) {
        guard let comment = comment else { return }
        replyingComment = comment
        commentInputBar.startReplyingTo(comment: comment)

        // Scroll table view to the comment in which you are replying to
        if let pathToCommentCell = dataSource.indexPath(for: .comment(comment: comment)) {
            tableView.scrollToRow(at: pathToCommentCell, at: .middle, animated: true)
        }
    }

    private func startAnnotationComment(_ annotation: CommentImageAnnoation) {
        editingAnnotation = annotation
        let point = CGPoint(x: annotation.xPosition, y: annotation.yPosition)
        commentInputBar.startAnnotationComment(point)
    }

    private func cancelActions() {

        // Reset state
        replyingComment = nil
        editingAnnotation = nil

        if let indexPath = dataSource.indexPath(for: .imageContent) {
            if let cell = tableView.cellForRow(at: indexPath) as? ImageContentTableViewCell {
                cell.imageContentView.removeTempAnnotation()
            }
        }
    }

    // MARK: - Handlers
    @objc func onClose() {
        dismiss(animated: true, completion: nil)
    }

    @objc func adjustForKeyboard(notification: Notification) {
        guard let keyboardValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }

        let keyboardScreenEndFrame = keyboardValue.cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)

        if notification.name == UIResponder.keyboardWillHideNotification {
            tableView.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 60, right: 0)
        } else {
            tableView.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: keyboardViewEndFrame.height - view.safeAreaInsets.bottom, right: 0)
        }

        tableView.scrollIndicatorInsets = tableView.contentInset
    }
}

// MARK: - UITableViewDataSource
extension CommentViewController {

    private func configureDataSource() {
        dataSource = UITableViewDiffableDataSource(tableView: tableView, cellProvider: { [weak self] (tableView, indexPath, cellType) -> UITableViewCell? in

            guard let self = self else { return nil }

            switch cellType {
            case .infoLabel:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: InfoLabelTableViewCell.self)
                cell.separatorInset = UIEdgeInsets(top: 0, left: tableView.bounds.width, bottom: 0, right: 0)
                return cell
            case .imageContent:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ImageContentTableViewCell.self)
                let imagePaths: [String] = self.note.imagePaths()?.map({ $0.0 }) ?? []
                cell.separatorInset = UIEdgeInsets(top: 0, left: tableView.bounds.width, bottom: 0, right: 0)
                cell.imageContentView.configureWithImagePaths(imagePaths)
                cell.imageContentView.onImageUpdated = { [weak self] in self?.updateUI() }

                let commentsWithAnnotaitons = self.comments.filter({ $0.imageAnnotation != nil })
                cell.imageContentView.addCommentAnnotations(commentsWithAnnotaitons)

                cell.imageContentView.onImageTap = { [weak self] imageAnnotation in
                    guard let self = self else { return }
                    cell.imageContentView.addTempAnnotation(imageAnnotation, withName: UserManager.firebaseName, andUserImage: UserManager.firebaseImageURL)
                    self.startAnnotationComment(imageAnnotation)
                }

                return cell
            case .comment(let comment):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: CommentTableViewCell.self)
                cell.configure(withComment: comment, isSubComment: comment.parentCommentID != nil)
                cell.onReply = { [weak self] comment in self?.replyTo(comment: comment) }
                return cell
            }
        })
    }

    private func updateUI() {

        var snapshot = NSDiffableDataSourceSnapshot<Section, Cell>()
        snapshot.appendSections([.main])

        switch note.noteType {
        case .thinkersNote, .documentNote, .photoNote, .whiteboardNote:
            snapshot.appendItems([.infoLabel, .imageContent])
        default:
            break
        }

        // Sort comments
        let sortedComments = comments.sorted(by: { $0.created < $1.created })
        let topLevelComments = sortedComments.filter({ $0.parentCommentID == nil })
        for topLevelComment in topLevelComments {
            snapshot.appendItems([.comment(comment: topLevelComment)])
            let subComments = sortedComments.filter({ $0.parentCommentID == topLevelComment.documentID })

            for commentIndex in 0..<subComments.count {
                snapshot.appendItems([.comment(comment: subComments[commentIndex])])
            }
        }

        dataSource.apply(snapshot, animatingDifferences: false, completion: nil)
    }
}

// MARK: - UITableViewDelegate
extension CommentViewController: MessageInputBarDelegate {

    func messageInputBar(_ inputBar: MessageInputBar, didPressSendButtonWith text: String) {

        // Check for annotation
        let annotation: CommentImageAnnoation? = self.editingAnnotation

        // Check for replying to comment
        let commentToReplyTo = replyingComment
        let parentCommentID = commentToReplyTo?.parentCommentID ?? commentToReplyTo?.documentID ?? nil

        // Send message
        Server.update.addComment(
            ThinkersComment(
                documentID: "",
                text: text,
                noteID: note.documentID,
                noteUserID: note.userID,
                created: Date(),
                authorName: UserManager.firebaseName,
                authorImageURL: UserManager.firebaseImageURL,
                authorUserID: UserManager.userID,
                parentCommentID: parentCommentID,
                deleted: nil,
                imageAnnotation: annotation
            )
        )

        Logger.event(.commentCreated)

        // Clear input bar and placeholders
        commentInputBar.reset()

        // Reset state
        replyingComment = nil
        editingAnnotation = nil

        if let indexPath = dataSource.indexPath(for: .imageContent) {
            if let cell = tableView.cellForRow(at: indexPath) as? ImageContentTableViewCell {
                cell.imageContentView.removeTempAnnotation()
            }
        }
    }
}
