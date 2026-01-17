//
//  SettingsViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import FirebaseAuth
import SafariServices
import UIKit
import SwiftUI
import SwiftKeychainWrapper

class SettingsViewController: UIViewController {

    enum Constants {
        static let manageTagsViewControllerID = "ManageTagsTableViewControllerID"

        @UserDefault(GlobalConstants.Debug.subscriptionOverride, defaultValue: false)
        static var debugSubscriptionOverride: Bool
    }

    struct Section: Hashable {
        var uid = UUID().uuidString
        var title: String?
        var cells: [Cell]
    }

    enum Cell {

        case accountHeader
        case spaceUsed

        case manageTags
        case cloudSync

        case notificationPermission
        case locationPermission
        case machineLearningToggle

        case helpAndSupport
        case appIntro
        case privacyPolicy
        case termsOfService
        case developerWebsite
        case rateAndReview
        case thinkersWorkshop

        case reportBetaBug
        case subscriptionOverride

        case logout

        var title: String? {
            switch self {
            case .helpAndSupport: return Strings.Settings.helpSupport
            case .appIntro: return "App Guide"
            case .privacyPolicy: return Strings.Settings.privacyPolicy
            case .termsOfService: return "Terms of Service"
            case .developerWebsite: return Strings.Settings.developerWebsite
            case .thinkersWorkshop: return Strings.Settings.thinkersWorkshop
            case .reportBetaBug: return "Report Bug"
            case .rateAndReview: return "Rate & Review ❤️"
            case .notificationPermission: return "Notifications"
            case .locationPermission: return "Location"
            case .machineLearningToggle: return "Machine Learning"
            case .subscriptionOverride: return "Subscription Override"
            default: return nil
            }
        }
    }

    private var config: [Section] = [
        Section(title: "ACCOUNT", cells: [
            .accountHeader
        ]),
        Section(title: "PREFERENCES", cells: [
            .manageTags,
            .cloudSync
        ]),
        Section(title: "PERMISSIONS", cells: [
            .notificationPermission,
            .locationPermission,
            .machineLearningToggle
        ]),
        Section(title: "ABOUT", cells: [
            .rateAndReview,
            .appIntro,
            .helpAndSupport,
            .privacyPolicy,
            .termsOfService,
            .developerWebsite
        ]),
        Section(title: nil, cells: [
            .logout
        ])
    ]

    // MARK: - Private Properties
    private var tableView: UITableView!
    private var isNotificationEnabled = false
    private var isLocationEnabled = false

    private var kloudlessAuth = KloudlessAuth()

    // MARK: - Initializers
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupNavbar()
        setupTableView()
        setupDebugOptions()

        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            PermissionManager.shared.isNotificationPermissionEnabled(completion: { [weak self] isEnabled in
                DispatchQueue.main.async { [weak self] in
                    self?.isNotificationEnabled = isEnabled
                    self?.tableView.reloadData()
                }
            })
        }
        
        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            SubscriptionManager.purchaserInfo { userInfo, isSubscribed in
                DispatchQueue.main.async { [weak self] in
                    if !isSubscribed || userInfo?.entitlements.active["periodType"]?.periodType == .trial {
                        self?.tableView.reloadData()
                    } else {
                        self?.tableView.reloadData()
                    }
                }
            }
        }
    }

    // MARK: - Private Properties
    private func setupNavbar() {
        navigationItem.title = Strings.Settings.settings

        let doneBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(onDone))
        navigationItem.rightBarButtonItem = doneBarButtonItem
    }

    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .grouped)
        tableView.delegate = self
        tableView.dataSource = self

        tableView.register(cellType: AccountHeaderTableViewCell.self)
        tableView.register(cellType: BaseSettingsTableViewCell.self)
        tableView.register(cellType: ToggleTableViewCell.self)
        tableView.register(cellType: PermissionTableViewCell.self)

        view.addSubview(tableView)
        tableView.addConstraintFill()
    }

    private func setupDebugOptions() {

        #if DEBUG
        config.append(
            Section(title: "DEBUG", cells: [
                .subscriptionOverride
            ])
        )
        #endif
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
            SubscriptionManager.reset()
            let loginViewController = LoginViewController().withTransparentNavigationBar
            SceneDelegate.shared.setRootView(loginViewController, options: SceneDelegate.logoutAnimation)
        } catch let signOutError as NSError {
            print("Error signing out: %@", signOutError)
        }
    }

    private func openDataSync() {
        Spinner.shared.show()
        DataSyncAuth.getAuthToken { [weak self] result in
            Spinner.shared.hide()
            switch result {
            case .success(let token):
                let url = "https://thkauth.web.app/main/settings?token=\(token)"
                self?.openLink(url: url)
            case .failure(let error):
                Logger.log(level: .error, "Could not get kloudless auth token: \(error.localizedDescription)")
            }
        }
    }

    private func openRateAndReview() {
        let appID = GlobalConstants.AppConfiguration.appStoreID
        guard let url = URL(string: "itms-apps://itunes.apple.com/app/" + "\(appID)" + "?action=write-review") else { return }
        guard UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    private func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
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

// MARK: - UITableViewDataSource
extension SettingsViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return config.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return config[section].cells.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return config[section].title
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cellType = config[indexPath.section].cells[indexPath.row]

        switch cellType {
        case .accountHeader:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: AccountHeaderTableViewCell.self)
            return cell

        case .manageTags:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: BaseSettingsTableViewCell.self)
            cell.imageView?.image = Asset.tags.image
            cell.textLabel?.text = Strings.ManageTags.manageTags
            cell.accessoryType = .disclosureIndicator
            return cell
            
        case .cloudSync:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: BaseSettingsTableViewCell.self)
            cell.imageView?.image = Asset.cloud.image
            cell.textLabel?.text = "Cloud Sync"
            cell.accessoryType = .disclosureIndicator
            cell.set(isPlusFeature: true)
            return cell

        case .notificationPermission:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: PermissionTableViewCell.self)
            cell.detailTextLabel?.text = isNotificationEnabled ? "ON" : "OFF"
            cell.textLabel?.text = cellType.title
            return cell

        case .locationPermission:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: PermissionTableViewCell.self)
            cell.detailTextLabel?.text = PermissionManager.shared.isLocationEnabled ? "ON" : "OFF"
            cell.textLabel?.text = cellType.title
            return cell

        case .machineLearningToggle:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ToggleTableViewCell.self)
            cell.textLabel?.text = cellType.title
            cell.toggle.isOn = KeychainWrapper.standard.bool(forKey: GlobalConstants.Keychain.machineLearningEnabled) ?? true
            cell.onToggleHanlder = { newValue in
                if newValue {
                    Logger.event(.enabledMachineLearning)
                } else {
                    Logger.event(.disabledMachineLearning)
                }
                KeychainWrapper.standard.set(newValue, forKey: GlobalConstants.Keychain.machineLearningEnabled)
            }
            return cell

        case .helpAndSupport,
             .appIntro,
             .privacyPolicy,
             .developerWebsite,
             .thinkersWorkshop,
             .reportBetaBug,
             .rateAndReview,
             .termsOfService:
            

            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: BaseSettingsTableViewCell.self)
            cell.imageView?.image = nil
            cell.textLabel?.text = cellType.title
            cell.accessoryType = .disclosureIndicator
            cell.textLabel?.textAlignment = .left
            cell.textLabel?.textColor = .label
            return cell

        case .logout:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: BaseSettingsTableViewCell.self)
            cell.imageView?.image = nil
            cell.textLabel?.text = Strings.Settings.logout
            cell.accessoryType = .none
            cell.textLabel?.textAlignment = .center
            cell.textLabel?.textColor = .systemRed
            return cell

        // DEBUG
        case .subscriptionOverride:
            let cell = tableView.dequeueReusableCell(for: indexPath, cellType: ToggleTableViewCell.self)
            cell.textLabel?.text = cellType.title
            cell.toggle.setOn(Constants.debugSubscriptionOverride, animated: false)
            cell.onToggleHanlder = { newValue in Constants.debugSubscriptionOverride = newValue }
            return cell

        default:
            return UITableViewCell()
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = config[indexPath.section].cells[indexPath.row]

        switch cellType {
        case .accountHeader: return 60
        default: return UITableView.automaticDimension
        }
    }
}

// MARK: - UITableViewDelegate
extension SettingsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let cellType = config[indexPath.section].cells[indexPath.row]

        switch cellType {
        case .accountHeader:
            let accountSettingsViewController = AccountSettingsTableViewController()
            show(accountSettingsViewController, sender: nil)

        case .manageTags:
            let manageTagsViewController = ManageTagsTableViewController()
            show(manageTagsViewController, sender: nil)

        case .cloudSync:

            Logger.event(.selectedDataSync)

            // Check if the user is subscribed
            SubscriptionManager.isSubscribed { [weak self] isSub in
                if isSub || (GlobalConstants.AppConfiguration.buildType == .subscriptionIgnoring) {
                    self?.openDataSync()
                } else {
                    let paywall = PaywallContentView(firstLaunch: true, onDismiss: { [weak self] in
                        self?.presentedViewController?.dismiss(animated: true, completion: nil)
                    })
                    let paywallViewController = UIHostingController(rootView: paywall)
                    paywallViewController.modalPresentationStyle = .fullScreen
                    self?.present(paywallViewController, animated: true, completion: nil)
                }
            }
        case .helpAndSupport:
            openLink(url: GlobalConstants.Links.help)
        case .appIntro:
            Logger.event(.selectedAppGuide)
            let guideViewController = GuideViewController(displayType: .guide).withDefaultNavigationController
            guideViewController.modalPresentationStyle = .fullScreen
            show(guideViewController, sender: nil)
        case .rateAndReview:
            openRateAndReview()
        case .notificationPermission:
            PermissionManager.shared.shouldPresentPushNotificationPermissionRequest { [weak self] shouldShowRequest in
                if shouldShowRequest {
                    PermissionManager.shared.requestNotificationPermission { [weak self] _ in
                        DispatchQueue.main.async { [weak self] in
                            self?.isNotificationEnabled = true
                            self?.tableView.reloadData()
                        }
                    }
                } else {
                    self?.openSettings()
                }
            }
        case .locationPermission:
            openSettings()
        case .privacyPolicy:
            openLink(url: GlobalConstants.Links.privacyPolicy)
        case .termsOfService:
            openLink(url: GlobalConstants.Links.termsOfService)
        case .developerWebsite:
            openLink(url: GlobalConstants.Links.developerWebsite)
        case .thinkersWorkshop:
            openLink(url: GlobalConstants.Links.workshop)
        case .reportBetaBug:
            openLink(url: GlobalConstants.Links.reportBetaBug)
        case .logout:
            confirmLogout()
        default:
            break
        }
    }
}
