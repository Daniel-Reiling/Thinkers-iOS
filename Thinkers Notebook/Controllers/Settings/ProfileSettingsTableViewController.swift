//
//  ProfileSettingsViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import SafariServices
import UIKit

class SettingsViewController: UITableViewController {

    enum SettingsLinks {
        static let help = "https://support.thinkersnotebook.com"
        static let privacyPolicy = "https://mythinkers.app/terms/"
        static let developerWebsite = "https://mythinkers.app"
        static let workshop = "https://www.thinkers-workshop.com"
        static let notebook = "https://thinkersnotebook.com"
    }

    enum Constants {
        static let manageTagsViewControllerID = "ManageTagsTableViewControllerID"
    }

    // MARK: - IBOutlets
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var accountTypeLabel: UILabel!
    @IBOutlet weak var userImageView: UIImageView!

    // MARK: - Private Properties
    private var listner: ListenerRegistration?

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        updateUserData()
        updateUI()
    }

    deinit {
        listner?.remove()
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationItem.title = Strings.Settings.settings

        let doneBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(onDone))
        navigationItem.rightBarButtonItem = doneBarButtonItem
    }

    private func updateUserData() {
        let database = Firestore.firestore()
        listner = database.collection("Users").document(UserManager.userID).addSnapshotListener { [weak self] snapshot, _ in
            guard let self = self else { return }
            guard let snapshot = snapshot, let dict = snapshot.data() else { return }
            guard let user: Thinker = ThinkersUser.decode(fromDict: dict, documentID: snapshot.documentID) else { return }
            self.nameLabel.text = user.name
            self.accountTypeLabel.text = "Free Account"
        }
    }

    private func updateUI() {
        userImageView.layer.cornerRadius = userImageView.bounds.width / 2
        userImageView.clipsToBounds = true

        if let imageURL = UserManager.firebaseImageURL, let url = URL(string: imageURL) {
            userImageView.kf.setImage(with: url)
        }
    }

    private func openLink(url: String) {
        guard let url = URL(string: url) else { return }
        let linkViewController = SFSafariViewController(url: url)
        linkViewController.preferredControlTintColor = .primaryColor
        present(linkViewController, animated: true)
    }

    private func confirmLogout() {
        let alertController = UIAlertController(title: Strings.Settings.logout, message: Strings.Settings.areYouSureYouWouldLikeToLogout, preferredStyle: .actionSheet)
        alertController.addAction(UIAlertAction(title: Strings.Settings.logout, style: .destructive, handler: { [weak self] (_) in self?.logout() }))
        alertController.addAction(UIAlertAction(title: Strings.Settings.cancel, style: .cancel, handler: nil))
        present(alertController, animated: true, completion: nil)
    }

    private func logout() {
        let firebaseAuth = Auth.auth()
        do {
            try firebaseAuth.signOut()
            let loginViewController = StoryboardScene.Login.initialScene.instantiate()
            SceneDelegate.shared.setRootView(loginViewController, options: SceneDelegate.logoutAnimation)
        } catch let signOutError as NSError {
            print("Error signing out: %@", signOutError)
        }
    }

    // MARK: - Handlers
    @objc func onDone() {
        dismiss(animated: true, completion: nil)
    }

    @objc func onManageTags() {
        let tagsViewController = ManageTagsTableViewController()
        show(tagsViewController, sender: nil)
    }
}

extension SettingsViewController {
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        if indexPath.section == 0 {
            if indexPath.row == 0 {
                let accountSettingsViewConroller = AccountSettingsTableViewController()
                navigationController?.pushViewController(accountSettingsViewConroller, animated: true)
            }
        } else if indexPath.section == 1 {
            switch indexPath.row {
            case 0:
                onManageTags()

            case 1:
                break

            default:
                break
            }
        } else if indexPath.section == 2 {
            switch indexPath.row {
            case 0:
                openLink(url: SettingsLinks.help)

            case 1:
                break

            case 2:
                openLink(url: SettingsLinks.privacyPolicy)

            case 3:
                openLink(url: SettingsLinks.developerWebsite)

            case 4:
                openLink(url: SettingsLinks.notebook)

            case 5:
                openLink(url: SettingsLinks.workshop)

            default:
                break
            }
        } else if indexPath.section == 3 {
            confirmLogout()
        }
    }
}
