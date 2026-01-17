//
//  AccountSettingsTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth
import AuthenticationServices
import CryptoKit
import GoogleSignIn

class AccountSettingsTableViewController: UITableViewController {

    enum Constants {
        static let emailAddressTableViewCellReuseID = "EmailAddressTableViewCellID"
        static let passwordTableViewCellReuseID = "PasswordTableViewCellID"
        static let deleteAccountTableViewCellReuseID = "DeleteAccountTableViewCellID"
    }

    struct AccountSettingSection {

        enum CellType {
            case profileInfo
            case subscriptionInfo
            case email
            case changePassword
            case deleteAccount
            case linkedAppleAccount
            case linkedGoogleAccount
            case linkedFacebookAccount
        }

        var title: String?
        var cells: [CellType]
    }

    // MARK: - Private Properties
    private var userListener: ListenerRegistration?
    private var user: ThinkersUser?
    private var sections: [AccountSettingSection] = []
    private var linkedAccounts: [String] = []

    private var currentNonce: String?

    // MARK: - Intitializers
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
        updateUI()
        loadUser()
        loadLinkedAccounts()
    }

    deinit {
        userListener?.remove()
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = Strings.AccountSettings.yourAccount
    }

    private func setupTableView() {
        self.tableView = UITableView(frame: self.tableView.frame, style: .grouped)
        tableView.register(PersonInfoTableViewCell.self, forCellReuseIdentifier: PersonInfoTableViewCell.reuseIdentifier)
        tableView.register(SubscriptionInfoTableViewCell.self, forCellReuseIdentifier: SubscriptionInfoTableViewCell.reuseIdentifier)
        tableView.register(LinkedAccountTableViewCell.self, forCellReuseIdentifier: LinkedAccountTableViewCell.reuseIdentifier)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Constants.emailAddressTableViewCellReuseID)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Constants.passwordTableViewCellReuseID)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: Constants.deleteAccountTableViewCellReuseID)
    }

    private func loadUser() {
        let database = Firestore.firestore()
        userListener = database.collection(FirebaseKeys.Collections.users).document(UserManager.userID).addSnapshotListener { [weak self] (snapshot, _) in
            guard let snapshot = snapshot, let data = snapshot.data() else { return }
            guard let user = ThinkersUser.decode(fromDict: data, documentID: snapshot.documentID) else { return }
            DispatchQueue.main.async {
                self?.user = user
                self?.updateUI()
            }
        }
    }

    private func updateUI() {
        var newSections: [AccountSettingSection] = []
        newSections.append(AccountSettingSection(title: nil, cells: [.profileInfo]))
        newSections.append(AccountSettingSection(title: Strings.AccountSettings.subscription, cells: [.subscriptionInfo]))
        newSections.append(AccountSettingSection(title: Strings.AccountSettings.emailAddress, cells: [.email]))

        if linkedAccounts.contains(FirebaseAuthLoginProvider.emailPassword.rawValue) {
            newSections.append(AccountSettingSection(title: Strings.AccountSettings.password, cells: [.changePassword]))
        }

        newSections.append(AccountSettingSection(title: Strings.AccountSettings.linkedAccounts, cells: [.linkedAppleAccount, .linkedGoogleAccount, .linkedFacebookAccount]))
        newSections.append(AccountSettingSection(title: nil, cells: [.deleteAccount]))
        self.sections = newSections
        self.tableView.reloadData()
    }

    private func showChangeNameScreen() {
        let changePasswordViewController = ChangeNameTableViewController(previousName: user?.name)
        navigationController?.pushViewController(changePasswordViewController, animated: true)
    }

    private func showChangePasswordScreen() {
        let changePasswordViewController = ChangePasswordTableViewController()
        navigationController?.pushViewController(changePasswordViewController, animated: true)
    }

    private func confirmAccountDeletion() {
        let alertController = UIAlertController(title: Strings.AccountSettings.delete, message: Strings.AccountSettings.deleteConfirmationMessage, preferredStyle: .actionSheet)
        alertController.addAction(UIAlertAction(title: Strings.AccountSettings.delete, style: .destructive, handler: { [weak self] (_) in self?.doubleConfirmAccountDeletaion() }))
        alertController.addAction(UIAlertAction(title: Strings.AccountSettings.cancel, style: .cancel, handler: nil))
        present(alertController, animated: true, completion: nil)
    }

    private func doubleConfirmAccountDeletaion() {
        let alertController = UIAlertController(title: Strings.AccountSettings.areYouSure, message: Strings.AccountSettings.doubleDeleteConfirmationMessage, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: Strings.AccountSettings.delete, style: .destructive, handler: { [weak self] (_) in self?.deleteAccount() }))
        alertController.addAction(UIAlertAction(title: Strings.AccountSettings.cancel, style: .cancel, handler: nil))
        present(alertController, animated: true, completion: nil)
    }

    private func deleteAccount() {
        print("Account deleted")
    }

    private func onImageEdit() {
        let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        alertController.addAction(UIAlertAction(title: Strings.AccountSettings.takeImage, style: .default, handler: { [weak self] (_) in self?.takeImage() }))
        alertController.addAction(UIAlertAction(title: Strings.AccountSettings.cameraRoll, style: .default, handler: { [weak self] (_) in self?.selectImageFromCameraRoll() }))
        alertController.addAction(UIAlertAction(title: Strings.AccountSettings.cancel, style: .cancel, handler: nil))
        present(alertController, animated: true, completion: nil)
    }

    private func takeImage() {
        ImagePickerController.shared.captureImageFromController(self, fromSource: .camera, allowsEditing: true) { (picker, pickerResult) in
            picker.dismiss(animated: true, completion: nil)

            switch pickerResult {
            case .success(let image):
                Server.update.replaceProfileImage(image) { (result) in
                    switch result {
                    case .success:
                        print("Success: Change image")
                    case .failure:
                        print("SHould show alert to user")
                    }
                }
            case .failure: break
            }
        }
    }

    private func selectImageFromCameraRoll() {
        ImagePickerController.shared.captureImageFromController(self, fromSource: .library, allowsEditing: true) { (picker, pickerResult) in
            picker.dismiss(animated: true, completion: nil)

            switch pickerResult {
            case .success(let image):
                Server.update.replaceProfileImage(image) { (result) in
                    switch result {
                    case .success:
                        print("Success: Change image")
                    case .failure:
                        print("SHould show alert to user")
                    }
                }
            case .failure: break
            }
        }
    }

    private func showPaywall() {
        let subscriptionViewController = SubscribeViewController()
        subscriptionViewController.onPurchaseCompleted = { [weak self] purchased in
            if purchased { self?.tableView.reloadData() }
        }

        let subNavbar = subscriptionViewController.withTransparentNavigationBar
        subNavbar.modalPresentationStyle = .fullScreen

        present(subNavbar, animated: true, completion: nil)
    }

    private func showCancellationMessage() {
        let alertController = UIAlertController(title: "Cancel", message: "Cancel your subscription at any time in Settings -> Apple ID in your phones settings.", preferredStyle: .alert)
        let settingsAction = UIAlertAction(title: "Settings", style: .default) { (_) in
            UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alertController.addAction(settingsAction)
        alertController.addAction(cancelAction)
        present(alertController, animated: true, completion: nil)
    }

    private func loadLinkedAccounts() {
        AuthenticationManager.shared.fetchSignInMethods(for: UserManager.firebaseEmail) { [weak self] (result) in
            guard let self = self else { return }
            switch result {
            case .failure(let error):
                Logger.log(level: .warn, error.localizedDescription)
            case .success(let providers):
                self.linkedAccounts = providers
                DispatchQueue.main.async { [weak self] in
                    self?.updateUI()
                }
            }
        }
    }

    private func linkLoginProvider(_ provider: FirebaseAuthLoginProvider) {

        Spinner.shared.show()

        // Check linked accounts first to make sure it is not already linked
        AuthenticationManager.shared.fetchSignInMethods(for: UserManager.firebaseEmail) { [weak self] (result) in
            guard let self = self else { return }

            switch result {
            case .failure(let error):
                Spinner.shared.hide()
                Logger.error(error)
            case .success(let providers):
                if !providers.contains(provider.rawValue) {
                    switch provider {
                    case .apple:
                        self.linkApple()
                    case .google:
                        self.linkGoogle()
                    case .facebook:
                        AuthenticationManager.shared.loginWithProvider(.facebook, fromViewController: self) { [weak self] (result) in
                            guard let self = self else { return }
                            switch result {
                            case .failure(let error):
                                Spinner.shared.hide()
                                ErrorManager.shared.displayError(from: self, error: error)
                            case .success(let credential):
                                self.linkWithCredential(credential)
                            }
                        }
                    case .emailPassword:
                        Spinner.shared.hide()
                        ErrorManager.shared.displayError(from: self, message: "Can not link email/password account.")
                    }
                } else {
                    Spinner.shared.hide()
                    Logger.log(level: .warn, "Attempted to link login provider that is already linked.")
                }
            }
        }
    }

    private func linkWithCredential(_ credential: AuthCredential) {
        Auth.auth().currentUser?.link(with: credential, completion: { [weak self] (dataResult, error) in

            if let error = error {
                Spinner.shared.hide()
                self?.updateUI()
                Logger.error(error)
                ErrorManager.shared.displayError(from: self, error: error)
                return
            }

            guard dataResult != nil else {
                Spinner.shared.hide()
                self?.updateUI()
                return
            }

            self?.loadLinkedAccounts()
        })
    }

    private func linkApple() {

        let nonce = Helper.randomNonceString()
        currentNonce = nonce
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]

        let inputData = Data(currentNonce!.utf8)
        let hashed = SHA256.hash(data: inputData)
        let hashString = hashed.compactMap { String(format: "%02x", $0) }.joined()
        request.nonce = hashString

        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }

    private func linkGoogle() {
        GIDSignIn.sharedInstance()?.presentingViewController = self
        GIDSignIn.sharedInstance()?.delegate = self
        GIDSignIn.sharedInstance()?.signIn()
    }

    private func unlinkLoginProvider(_ provider: FirebaseAuthLoginProvider) {

        if linkedAccounts.count <= 1 {
            return
        }

        Auth.auth().currentUser?.unlink(fromProvider: provider.rawValue) { [weak self] (user, error) in

            if let error = error {
                self?.updateUI()
                Logger.error(error)
                ErrorManager.shared.displayError(from: self, error: error)
                return
            }

            guard user != nil else {
                self?.updateUI()
                ErrorManager.shared.displayError(from: self, message: "Could not unlink account.")
                return
            }

            Logger.log(level: .info, "Unlinked \(provider.rawValue)")

            self?.loadLinkedAccounts()
        }
    }
}

// MARK: - UITableViewDataSource
extension AccountSettingsTableViewController {

    override func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].cells.count
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch sections[indexPath.section].cells[indexPath.row] {
        case .profileInfo: return 70.0
        case .subscriptionInfo: return 60.0
        default: return 44
        }
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].title
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch sections[indexPath.section].cells[indexPath.row] {
        case .profileInfo:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: PersonInfoTableViewCell.reuseIdentifier) as? PersonInfoTableViewCell else {
                return UITableViewCell()
            }
            cell.personNameLabel.text = user?.name
            cell.personImageView.configure(withUser: user)
            cell.imageButtonHandler = { [weak self] in
                self?.onImageEdit()
            }
            return cell
        case .subscriptionInfo:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: SubscriptionInfoTableViewCell.reuseIdentifier) as? SubscriptionInfoTableViewCell else {
                return UITableViewCell()
            }
            cell.onSubscribe = { [weak self] in self?.showPaywall() }
            cell.onCancelSubscription = { [weak self] in self?.showCancellationMessage()}
            return cell
        case .email:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: Constants.emailAddressTableViewCellReuseID) else {
                return UITableViewCell()
            }
            cell.textLabel?.text = user?.email
            cell.selectionStyle = .none
            return cell
        case .changePassword:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: Constants.passwordTableViewCellReuseID) else {
                return UITableViewCell()
            }
            cell.textLabel?.text = Strings.AccountSettings.changePassword
            cell.accessoryType = .disclosureIndicator
            return cell
        case .deleteAccount:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: Constants.deleteAccountTableViewCellReuseID) else {
                return UITableViewCell()
            }
            cell.textLabel?.text = Strings.AccountSettings.deleteAccount
            cell.textLabel?.textAlignment = .center
            cell.textLabel?.textColor = .systemRed
            return cell
        case .linkedAppleAccount:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: LinkedAccountTableViewCell.reuseIdentifier) as? LinkedAccountTableViewCell else {
                return UITableViewCell()
            }
            cell.linkedSwitch.setOn(linkedAccounts.contains(FirebaseAuthLoginProvider.apple.rawValue), animated: false)
            cell.textLabel?.text = Strings.AccountSettings.apple
            cell.onSwitchOn = { [weak self] in self?.linkLoginProvider(.apple) }
            cell.onSwitchOff = { [weak self] in self?.unlinkLoginProvider(.apple) }
            return cell
        case .linkedGoogleAccount:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: LinkedAccountTableViewCell.reuseIdentifier) as? LinkedAccountTableViewCell else {
                return UITableViewCell()
            }
            cell.textLabel?.text = Strings.AccountSettings.google
            cell.linkedSwitch.setOn(linkedAccounts.contains(FirebaseAuthLoginProvider.google.rawValue), animated: false)
            cell.onSwitchOn = { [weak self] in self?.linkLoginProvider(.google) }
            cell.onSwitchOff = { [weak self] in self?.unlinkLoginProvider(.google) }
            return cell
        case .linkedFacebookAccount:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: LinkedAccountTableViewCell.reuseIdentifier) as? LinkedAccountTableViewCell else {
                return UITableViewCell()
            }
            cell.linkedSwitch.setOn(linkedAccounts.contains(FirebaseAuthLoginProvider.facebook.rawValue), animated: false)
            cell.textLabel?.text = Strings.AccountSettings.facebook
            cell.onSwitchOn = { [weak self] in self?.linkLoginProvider(.facebook) }
            cell.onSwitchOff = { [weak self] in self?.unlinkLoginProvider(.facebook) }
            return cell
        }
    }
}

// MARK: - UITableViewDelegate
extension AccountSettingsTableViewController {

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        switch sections[indexPath.section].cells[indexPath.row] {
        case .profileInfo: showChangeNameScreen()
        case .changePassword: showChangePasswordScreen()
        case .deleteAccount: confirmAccountDeletion()
        default: break
        }
    }
}

// MARK: - ASAuthorizationControllerDelegate
extension AccountSettingsTableViewController: ASAuthorizationControllerDelegate {

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {

        guard let nonce = currentNonce else {
            Spinner.shared.hide()
            self.updateUI()
            print("ERROR: Callback recieved but no request was sent")
            return
        }

        AuthenticationManager.shared.appleLoginFlow(with: authorization, nonce: nonce) { [weak self] (result) in
            guard let self = self else { return }
            switch result {
            case .failure(let error):
                Logger.error(error)
                ErrorManager.shared.displayError(from: self, error: error)
                Spinner.shared.hide()
                self.updateUI()
            case .success(let credential):
                self.linkWithCredential(credential)
            }
        }
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        Spinner.shared.hide()
        Logger.error(error)
    }
}

extension AccountSettingsTableViewController: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        self.view.window!
    }
}

// MARK: - GIDSignInDelegate
extension AccountSettingsTableViewController: GIDSignInDelegate {

    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!) {

        if let error = error {
            Spinner.shared.hide()
            Logger.error(error)
            ErrorManager.shared.displayError(from: self, error: error)
            return
        }

        guard let idToken = user.authentication.idToken else {
            Spinner.shared.hide()
            return
        }

        guard let accessToken = user.authentication.accessToken else {
            Spinner.shared.hide()
            return
        }

        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
        self.linkWithCredential(credential)
    }
}
