//
//  ActivityTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/29/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Combine
import UIKit
import SwiftUI
import FirebaseFirestore

class ActivityTableViewController: BaseTableViewController {

    enum Constants {
        @UserDefault(GlobalConstants.UserDefaultKeys.lastAnnouncementDismissDate, defaultValue: nil)
        static var lastAnnouncementDismissDate: Date?

        @UserDefault(GlobalConstants.UserDefaultKeys.hasSelectedLearnMore, defaultValue: false)
        static var hasSelectedLearnMore: Bool

        @UserDefault(GlobalConstants.UserDefaultKeys.hasDismissedNotificationPromt, defaultValue: false)
        static var hasDismissedNotificationPromt: Bool

        @UserDefault(GlobalConstants.UserDefaultKeys.showOnlyUnreadComments, defaultValue: false)
        static var showOnlyUnreadComments: Bool
    }

    // MARK: - Types
    enum Section {
        case announcements
        case comments
    }

    enum Cell: Hashable {
        case whatsNewHeader
        case commentsHeader
     
        case learnMore
        case notificationPrompt
        case noCommentsLabel
        case noUnreadCommentsLabel
        case announcement(announcementID: String)
        case comment(comment: ThinkersComment)
    }

    // MARK: - Private Properties
    private var announcements: [Announcement] = []
    private var comments: [ThinkersComment] = []
    private var notes: [ThinkersNote] = []
    private var dataSource: UITableViewDiffableDataSource<Section, Cell>!
    private var observerRegistrations: [ObserverRegistration] = []
    private var showNotificationPermissionPrompt = false

    // MARK: - Initializers
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UITableViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupTableView()
        configureDataSource()
        observeComments()
        observeNotes()
        loadNewAnnouncements()
        checkForNotificationPermssionPrompt()
    }

    // MARK: - Public Methods
    func handleUniversalLink(to messageID: String) {
        if let comment = self.comments.first(where: { $0.documentID == messageID }) {
            if let noteForComment = self.notes.first(where: { $0.documentID == comment.noteID }) {

                if let navigationController = navigationController {
                    if let topVC = navigationController.topViewController as? NoteViewController {
                        topVC.presentedViewController?.dismiss(animated: false, completion: nil)
                        navigationController.popToViewController(self, animated: false)
                    }
                }

                let noteViewController = NoteViewController(note: noteForComment)
                noteViewController.commentToShow = comment
                show(noteViewController, sender: nil)
            }
        }
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = Strings.Activity.messages
        navigationItem.largeTitleDisplayMode = .always

        let optionsBarButtonItem = UIBarButtonItem(image: UIImage(systemSymbol: .ellipsis), style: .plain, target: self, action: #selector(displayMenu))
        navigationItem.rightBarButtonItem = optionsBarButtonItem
    }

    private func setupTableView() {
        tableView.tableFooterView = UIView()
        tableView.register(cellType: ActivityHeaderTableViewCell.self)
        tableView.register(cellType: ActivityAnnouncementTableViewCell.self)
        tableView.register(cellType: ActivityCommentTableviewCell.self)
        tableView.register(cellType: ActivityEmptyCommentsTableViewCell.self)
    }

    private func loadNewAnnouncements() {
        Server.fetch.fetchNewAnnouncements { [weak self] (result) in
            guard let self = self else { return }
            switch result {
            case .success(let announcements):
                self.announcements = announcements
                self.updateUI(animated: true)
            case .failure:
                ErrorManager.shared.displayError(from: self)
            }
        }
    }

    private func observeComments() {
        cancellables.append(
            Server.mainViewModel.$comments.sink(receiveValue: { [weak self] comments in
                self?.comments = comments.filter({ $0.authorUserID != UserManager.userID }).sorted(by: { $0.created > $1.created })
                self?.updateUI(animated: true)
            })
        )
    }

    private func observeNotes() {
        cancellables.append(
            Server.mainViewModel.$notes.sink(receiveValue: { [weak self] notes in
                self?.notes = notes
                self?.updateUI(animated: false)
            })
        )
    }

    private func dissmissAnnouncements() {
        Constants.lastAnnouncementDismissDate = Date()
        Constants.hasDismissedNotificationPromt = true
        Constants.hasSelectedLearnMore = true
        announcements.removeAll()
        updateUI(animated: true)
    }

    private func markAllNotificationsRead() {
        Server.update.markAllCommentsRead()
    }

    private func askForNotificationPermission() {
        PermissionManager.shared.requestNotificationPermission { [weak self] _ in
            guard let self = self else { return }
            self.showNotificationPermissionPrompt = false
            self.updateUI(animated: true)
        }
    }

    private func showAppGuide() {
        let appGuide = GuideViewController(displayType: .guide).withBaseNavigationController
        appGuide.modalPresentationStyle = .fullScreen
        present(appGuide, animated: true, completion: { [weak self] in
            self?.updateUI(animated: false)
        })
    }

    private func checkForNotificationPermssionPrompt() {
        PermissionManager.shared.shouldPresentPushNotificationPermissionRequest { [weak self] shouldShow in
            guard let self = self else { return }
            self.showNotificationPermissionPrompt = shouldShow
            self.updateUI()
        }
    }

    // MARK: - Handlers
    @objc func displayMenu() {
        
        let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)

        let title = Constants.showOnlyUnreadComments ? "Show all comments" : "Show unread comments only"
        let toggleOnlyUnread = UIAlertAction(title: title, style: .default) { [weak self] (_) in
            Constants.showOnlyUnreadComments = !Constants.showOnlyUnreadComments
            self?.updateUI(animated: true)
        }

        let markAllAsRead = UIAlertAction(title: "Mark all as read", style: .default) { [weak self] (_) in
            self?.markAllNotificationsRead()
        }
        alertController.addActions(actions: [cancelAction, toggleOnlyUnread, markAllAsRead])
        present(alertController, animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource
extension ActivityTableViewController {

    private func configureDataSource() {

        dataSource = UITableViewDiffableDataSource<Section, Cell>(tableView: tableView, cellProvider: { [weak self] (tableView, indexPath, type) -> UITableViewCell? in
            guard let self = self else { return nil }

            switch type {
            case .commentsHeader:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityHeaderTableViewCell.self)
                cell.configure("Comments", buttonTitle: nil, buttonHandler: nil)
                self.configureSeparator(forCell: cell, withCellType: type)
                return cell
            case .learnMore:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityAnnouncementTableViewCell.self)
                cell.titleLabel.text = "App Guide"
                cell.subtitleLabel.text = "Learn how to use your THINKERS App with the App Guide; available in Settings."
                cell.thumbnailImageView.image = UIImage(named: "guide_header")
                self.configureSeparator(forCell: cell, withCellType: type)
                return cell
            case .notificationPrompt:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityAnnouncementTableViewCell.self)
                cell.titleLabel.text = "Enable push notifications"
                cell.subtitleLabel.text = "Get alerts for new comments."
                cell.thumbnailImageView.image = UIImage(named: "notification_banner")
                self.configureSeparator(forCell: cell, withCellType: type)
                return cell
            case .whatsNewHeader:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityHeaderTableViewCell.self)
                cell.configure("What's New", buttonTitle: "Dismiss") { [weak self] in
                    self?.dissmissAnnouncements()
                }
                self.configureSeparator(forCell: cell, withCellType: type)
                return cell
            case .announcement:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityAnnouncementTableViewCell.self)
                guard let announcement = self.annoucement(forIndexPath: indexPath) else { return nil }
                cell.titleLabel.text = announcement.title
                cell.subtitleLabel.text = announcement.subtitle
                if let url = URL(string: announcement.thumbnailURL) {
                    cell.thumbnailImageView.kf.setImage(with: url)
                }
                self.configureSeparator(forCell: cell, withCellType: type)
                return cell
            case .comment(let comment):
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityCommentTableviewCell.self)
                cell.configure(withComment: comment, isRead: comment.readByUser ?? false)
                self.configureSeparator(forCell: cell, withCellType: type)
                if let noteForComment = self.notes.first(where: { $0.documentID == comment.noteID }) {
                    cell.noteImageView.configure(withNote: noteForComment)
                }
                return cell
            case .noCommentsLabel:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityEmptyCommentsTableViewCell.self)
                cell.configure(Strings.Activity.noCommentsTitle, subtitle: Strings.Activity.noCommentsSubtitle)
                self.configureSeparator(forCell: cell, withCellType: type)
                return cell
            case .noUnreadCommentsLabel:
                let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ActivityEmptyCommentsTableViewCell.self)
                cell.configure(Strings.Activity.noUnreadCommentsTitle, subtitle: Strings.Activity.noUnreadCommentsSubtitle)
                self.configureSeparator(forCell: cell, withCellType: type)
                return cell
            }
        })
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let type = dataSource.itemIdentifier(for: indexPath)
        switch type {
        case .whatsNewHeader, .commentsHeader: return 44
        case .comment, .learnMore, .notificationPrompt: return 120
        default: return UITableView.automaticDimension
        }
    }

    private func configureSeparator(forCell cell: UITableViewCell, withCellType cellType: Cell) {
        switch cellType {
        case .whatsNewHeader,
             .commentsHeader,
             .announcement,
             .notificationPrompt,
             .learnMore,
             .noCommentsLabel,
             .noUnreadCommentsLabel:
            cell.separatorInset = UIEdgeInsets(top: 0, left: UIScreen.main.bounds.width, bottom: 0, right: 0)
        default: break
        }
    }

    private func updateUI(animated: Bool = false, shouldReload: Bool = false) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Cell>()

        // Get comment items
        var commentsToShow: [ThinkersComment]
        let unreadComments = comments.filter({ ($0.readByUser ?? false) == false })

        if Constants.showOnlyUnreadComments {
            commentsToShow = unreadComments
        } else {
            commentsToShow = self.comments
        }
        let items = commentsToShow.map({ Cell.comment(comment: $0) })

        // Add announcements
        let showLearnMore = !Constants.hasSelectedLearnMore
        let showFreeNotebookPromo = !Constants.hasDismissedNotificationPromt
        let showNotificationPrompt = !Constants.hasDismissedNotificationPromt && showNotificationPermissionPrompt

        if announcements.count > 0 || showNotificationPrompt || showLearnMore {
            snapshot.appendSections([.announcements])
            snapshot.appendItems([.whatsNewHeader])

            if showLearnMore {
                snapshot.appendItems([.learnMore])
            }

            if showNotificationPrompt {
                snapshot.appendItems([.notificationPrompt])
            }

            let announcementCells = announcements.map({ Cell.announcement(announcementID: $0.documentID) })
            snapshot.appendItems(announcementCells)
        }

        snapshot.appendSections([.comments])
        snapshot.appendItems([.commentsHeader])

        // Show comments or empty comment label
        if !items.isEmpty {
            snapshot.appendItems(items)
        } else if comments.isEmpty {
            snapshot.appendItems([.noCommentsLabel])
        } else if !comments.isEmpty && unreadComments.isEmpty {
            snapshot.appendItems([.noUnreadCommentsLabel])
        }

        if shouldReload {
            snapshot.reloadItems(items)
        }

        DispatchQueue.main.async { [weak self] in
            self?.dataSource.apply(snapshot, animatingDifferences: animated, completion: nil)
        }

        var notificationCount = unreadComments.count + announcements.count
        if showNotificationPrompt {
            notificationCount += 1
        }
        if showLearnMore {
            notificationCount += 1
        }

        // Set the correct number for the tab bar badge
        DispatchQueue.main.async { [weak self] in

            if notificationCount > 0 {
                self?.navigationController?.tabBarItem.badgeValue = "\(notificationCount)"
            } else if showLearnMore || showNotificationPrompt {
                self?.navigationController?.tabBarItem.badgeValue = ""
            } else {
                self?.navigationController?.tabBarItem.badgeValue = nil
            }
        }
    }

    private func annoucement(forIndexPath indexPath: IndexPath) -> Announcement? {
        return announcements[safe: indexPath.row - 1]
    }
}

// MARK: - UITableViewDelegate
extension ActivityTableViewController {

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)
        let type = dataSource.itemIdentifier(for: indexPath)

        switch type {
        case .learnMore:
            showAppGuide()
        case .notificationPrompt:
            askForNotificationPermission()
        case .announcement:
            guard let announcement = annoucement(forIndexPath: indexPath) else { return }
            guard let url = ThinkersURL.announcementWebpageURL(announcementID: announcement.documentID) else { return }
            let webViewController = WebViewController(initialURL: url.absoluteString, title: Strings.Activity.whatSNew)
            show(webViewController, sender: nil)
        case .comment(let comment):
            guard let note = self.notes.first(where: { $0.documentID == comment.noteID }) else { return }
            let noteViewController = NoteViewController(note: note)
            noteViewController.commentToShow = comment
            Logger.event(.commentTapped)
            show(noteViewController, sender: nil)
            Server.update.markCommentRead(comment, toValue: true, completion: { [weak self] in
                self?.updateUI(animated: false, shouldReload: true)
            })
        default:
            break
        }
    }
}
