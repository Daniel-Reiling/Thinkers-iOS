//
//  LoginViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/23/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import AuthenticationServices
import CryptoKit
import GoogleSignIn
import SafariServices
import UIKit
import FirebaseAuth
import FirebaseAnalytics

typealias LoginResult = (Result<ThinkersUser, AuthenticationManager.LoginError>)

extension Notification.Name {
    static let userLoggedInNotification = Notification.Name(rawValue: "userLoggedInNotification")
    static let userCreatedNotification = Notification.Name(rawValue: "userCreatedNotification")
}

enum LoginViewState {
    case initial, extended
}

class LoginViewController: BaseViewController, NotificationTokenStore {

    // MARK: - UI
    lazy var loginProviderStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 10
        return stackView
    }()

    lazy var privacyButton: UIButton = {
        let button = UIButton(type: .system)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        button.setTitle(Strings.bySigningInYouAcceptOurTermsOfUseAndPrivacyPolicy, for: .normal)
        button.setTitleColor(.secondaryLabel, for: .normal)
        button.backgroundColor = .red
        button.titleLabel?.numberOfLines = 0
        return UIButton()
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Do more with your best ideas"
        label.font = UIFont.preferredFont(for: .title2, weight: .bold)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Sign in to capture, organize, and share your ideas."
        label.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var privacyLabel: UILabel = {
        let label = UILabel()
        label.text = Strings.bySigningInYouAcceptOurTermsOfUseAndPrivacyPolicy
        label.font = .systemFont(ofSize: 13)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0

        return label
    }()

    lazy var imageView: UIView = {
        let imageView = UIImageView(image: UIImage(named: "onboarding_header"))
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        return imageView
    }()

    lazy var imageContainer = UIView()

    var titleStackView: UIStackView!
    
    // MARK: - Buttons
    let googleLoginButton = SignInOptionTypeButton(title: Strings.signInWithGoogle, asset: Asset.googleIcon, color: Asset.googleRed.color)
    let facebookLoginButton = SignInOptionTypeButton(title: Strings.signInWithFacebook, asset: Asset.facebookIcon, color: Asset.facebookBlue.color)
    let emailLoginButton = SignInOptionTypeButton(title: Strings.signInWithEmail, asset: Asset.emailIcon, color: Asset.emailGray.color)
    let signInOptions = SignInOptionsButton(title: Strings.viewOtherSignInOptions)
    
    let spacers = [Divider(), CustomSpacer()]

    // MARK: - Public Properties
    var tempFolder: TemporaryOnboaringFolder?
    var tempNote: TemporaryOnboardingNote?
    
    // MARK: - Private Properties
    private var currentNonce: String?
    private var tokens = [NotificationToken]()
    private var state: LoginViewState = .initial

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
        setupUI()
        setupLoginButtons()
        addObservers()
        setupTosButton()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        let yPoint = view.safeAreaInsets.top + 16
        let width = view.bounds.width - 32
        let height = (titleStackView?.frame.minY ?? 200) - yPoint - 16

        imageContainer.frame = CGRect(x: 16,
                                      y: yPoint,
                                      width: width,
                                      height: height)
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = ""
    }

    private func setupUI() {

        view.backgroundColor = .customSystemBackground

        view.addSubview(privacyLabel)
        privacyLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            privacyLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            privacyLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            privacyLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])

        view.addSubview(loginProviderStackView)
        loginProviderStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            loginProviderStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            loginProviderStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            loginProviderStackView.bottomAnchor.constraint(equalTo: privacyLabel.topAnchor, constant: -32)
        ])

        titleStackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        titleStackView.axis = .vertical
        titleStackView.spacing = 20

        view.addSubview(titleStackView)
        titleStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleStackView.bottomAnchor.constraint(equalTo: loginProviderStackView.topAnchor, constant: -32),
            titleStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            titleStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16)
        ])

        titleStackView.setContentHuggingPriority(.defaultHigh, for: .vertical)
        titleStackView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        loginProviderStackView.setContentHuggingPriority(.defaultHigh, for: .vertical)

        privacyLabel.setContentHuggingPriority(.defaultHigh, for: .vertical)

        imageContainer.addSubview(imageView)
        imageView.addConstraintFill()
        view.addSubview(imageContainer)
    }

    private func setupLoginButtons() {
        let appleButton = CustomAppleButton()
        appleButton.addTarget(self, action: #selector(onAppleLogin), for: .touchUpInside)
        appleButton.addConstraintHeight(44)

        googleLoginButton.setTitleColor(.black, for: .normal)
        googleLoginButton.addTarget(self, action: #selector(onGoogleLogin), for: .touchUpInside)
        googleLoginButton.isHidden = true

        facebookLoginButton.setTitleColor(.black, for: .normal)
        facebookLoginButton.addTarget(self, action: #selector(onFacebookLogin), for: .touchUpInside)
        facebookLoginButton.isHidden = true

        emailLoginButton.setTitleColor(.black, for: .normal)
        emailLoginButton.addTarget(self, action: #selector(onEmailLogin), for: .touchUpInside)
        emailLoginButton.isHidden = true
        
        spacers.forEach { $0.isHidden = true }
        
        signInOptions.add(for: .touchUpInside) { [weak self] in
            guard let self = self else { return }
            UIView.animate(withDuration: 0.5,
                           delay: 0.0,
                           usingSpringWithDamping: 2.5,
                           initialSpringVelocity: 1,
                           options: [],
                           animations: {
                            self.toggleState(to: self.state == .initial ? .extended : .initial)
                            self.loginProviderStackView.layoutIfNeeded()
            }, completion: nil)
        }

        let customSpacer = CustomSpacer()
        customSpacer.addConstraintHeight(10)
      
        let views = [appleButton, customSpacer] + spacers + [signInOptions]
        for view in views {
            loginProviderStackView.addArrangedSubview(view)
        }
        signInOptions.addConstraintHeight(43)
        
        let providerButtons = [googleLoginButton, facebookLoginButton, emailLoginButton]
        for button in providerButtons {
            loginProviderStackView.addArrangedSubview(button)
            button.addConstraintHeight(44)
        }
    }
    
    private func setupTosButton() {
        let tapGesture = UITapGestureRecognizer.init(target: self, action: #selector(tappedOnLabel(_:)))
        tapGesture.numberOfTouchesRequired = 1
        privacyLabel.addGestureRecognizer(tapGesture)
        privacyLabel.isUserInteractionEnabled = true
//        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(onTOS))
//        privacyLabel.addGestureRecognizer(tapGestureRecognizer)
//        privacyLabel.isUserInteractionEnabled = true
    }

    private func addObservers() {
        let notificationCenter = NotificationCenter.default
        addObserverToken(
            notificationCenter.observe(name: .userLoggedInNotification,
                                       object: nil,
                                       queue: .main) { [weak self] notification in
                                        guard let self = self, let result = notification.object as? LoginResult else { return }

                                        DispatchQueue.main.async { [weak self] in
                                            guard let self = self else { return }
                                            self.handleLoginResult(result: result, isNewUser: false)
                                        }

            }
        )

        addObserverToken(
            notificationCenter.observe(name: .userCreatedNotification,
                                       object: nil,
                                       queue: .main) { [weak self] notification in
                                        guard let self = self, let result = notification.object as? LoginResult else { return }

                                        DispatchQueue.main.async { [weak self] in
                                            guard let self = self else { return }
                                            self.handleLoginResult(result: result, isNewUser: true)
                                        }

            }
        )
    }

    private func handleLoginResult(result: LoginResult, isNewUser: Bool?) {

        switch result {
        case .failure(let error):

            // Check to see if the error was because there is an old account
            if error.localizedDescription == AuthenticationManager.LoginError.version2AccountExist.localizedDescription {
                userHasOldAccount()
                return
            }

            Logger.log(level: .error, "Could not login successfully.")
            ErrorManager.shared.displayError(from: self, message: error.localizedDescription)
        case .success:
            userLoggedIn(newAccount: isNewUser ?? false)
        }
    }
    
    private func toggleState(to state: LoginViewState) {
        let isInitial = state == .initial
        signInOptions.isHidden = !isInitial
        facebookLoginButton.isHidden = isInitial
        googleLoginButton.isHidden = isInitial
        emailLoginButton.isHidden = isInitial
        signInOptions.alpha = isInitial ? 1.0 : 0.0
        facebookLoginButton.alpha = isInitial ? 0.0 : 1.0
        googleLoginButton.alpha = isInitial ? 0.0 : 1.0
        emailLoginButton.alpha = isInitial ? 0.0 : 1.0
        spacers.forEach {
            $0.isHidden = isInitial
            $0.alpha = isInitial ? 0.0 : 1.0
        }
    }

    private func userHasOldAccount() {
        let upgradeViewController = UpgradeViewController()
        upgradeViewController.onCompleted = { [weak self] completed in
            if !completed {
                Logger.log(level: .error, "Unable to transfer old user documents to new notes.")
            }
            self?.userLoggedIn(newAccount: false)
        }
        let navController = upgradeViewController.withBaseNavigationController
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true, completion: nil)
    }

    private func userLoggedIn(newAccount: Bool) {

        Spinner.shared.show()

        if newAccount {
            createExamplesFolder { [weak self] in
                self?.createTempFolder()
            }
        } else {
            createTempFolder()
        }
    }

    private func createExamplesFolder(completion: @escaping (() -> Void)) {
        ExamplesCreator().createExamples(forUserID: UserManager.userID) { created in
            if !created {
                Logger.log(level: .error, "Could not create examples folder.")
            } else {
                Logger.log(level: .error, "Successfully created examples folder.")
            }

            completion()
        }
    }

    private func createTempFolder() {

        // Create new folder and note if present from onboarding
        if let tempFolder = tempFolder, let tempNote = tempNote {

            Logger.event(.onboardingContentCreated)

            var newFolder = ThinkersFolder(documentID: "",
                                           parentID: nil,
                                           userID: UserManager.userID,
                                           name: GlobalConstants.OnboardingInformation.newFolderName,
                                           description: "This is your first folder. You can create as many folders as you want and organize them however you would like.",
                                           itemCount: 0,
                                           created: Date(),
                                           lastAccessed: Date(),
                                           backgroundColor: tempFolder.backgroundColor,
                                           backgroundImageURL: tempFolder.backgroundImageURL,
                                           isShared: false,
                                           shortLink: nil)

            guard let newFolderID = Server.update.addFolder(newFolder) else {
                proccedToMainScreen()
                return
            }

            newFolder.documentID = newFolderID

            NoteCreator().newNoteFromTemp(tempNote, parentFolder: newFolder) { [weak self] result in
                switch result {
                case .failure(let error):
                    Logger.log(level: .error, "Could not create new note from onboarding \(error.localizedDescription)")
                case .success:
                    self?.proccedToMainScreen()
                }
            }
        } else {
            // No new folder/note from onboarding
            proccedToMainScreen()
        }
    }

    private func proccedToMainScreen() {
        Spinner.shared.hide()
        let mainViewController = StoryboardScene.Main.initialScene.instantiate()
        SceneDelegate.shared.setRootView(mainViewController, options: SceneDelegate.loginAnimation)
    }

    private func selected(link: String) {

        print("link selected: \(link)")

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
    @objc func onAppleLogin() {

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

    @objc func onGoogleLogin() {
        GIDSignIn.sharedInstance()?.presentingViewController = self
        GIDSignIn.sharedInstance()?.delegate = self
        GIDSignIn.sharedInstance()?.signIn()
    }

    @objc func onFacebookLogin() {
        let authentication = AuthenticationManager.shared
        authentication.facebookLogin(from: self) { [weak self] result, newUser in
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.handleLoginResult(result: result, isNewUser: newUser)
            }
        }
    }

    @objc func onEmailLogin() {
        navigationController?.pushViewController(InitialEmailViewController(), animated: true)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

    @objc func onTOS() {
        guard let url = URL(string: GlobalConstants.Links.termsOfService) else { return }
        openWebURL(url)
    }

    @objc func tappedOnLabel(_ gesture: UITapGestureRecognizer) {
        guard let text = privacyLabel.text else { return }
        let tosRange = (text as NSString).range(of: "Terms of Use")
        let privacyPolicyRange = (text as NSString).range(of: "Privacy Policy.")
        if gesture.didTapAttributedTextInLabel(label: privacyLabel, inRange: tosRange) {
            guard let url = URL(string: GlobalConstants.Links.termsOfService) else { return }
            openWebURL(url)
        } else if gesture.didTapAttributedTextInLabel(label: privacyLabel, inRange: privacyPolicyRange) {
            guard let url = URL(string: GlobalConstants.Links.privacyPolicy) else { return }
            openWebURL(url)
        }
    }

}

// MARK: - ASAuthorizationControllerDelegate
extension LoginViewController: ASAuthorizationControllerDelegate {

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {

        guard let nonce = currentNonce else {
            print("ERROR: Callback recieved but no request was sent")
            return
        }

        AuthenticationManager.shared.appleLogin(with: authorization, nonce: nonce) { [weak self] result, newUser in
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.handleLoginResult(result: result, isNewUser: newUser)
            }
        }
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        Logger.log(level: .warn, "Apple login did complete with error: \(error.localizedDescription)")
    }
}

extension LoginViewController: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        self.view.window!
    }
}

// MARK: - GIDSignInDelegate
extension LoginViewController: GIDSignInDelegate {

    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!) {
        
        guard error == nil else {
            AlertManager.shared.alertMessage(title: Strings.warning,
                                             text: error!.localizedDescription,
                                             shouldDismiss: false)
            return
        }

        guard let idToken = user.authentication.idToken else { return }
        guard let accessToken = user.authentication.accessToken else { return }

        var overridingComponents = UserCreationOverridingComponents()
        overridingComponents.imageURL = user.profile.imageURL(withDimension: 500)?.absoluteString

        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
        AuthenticationManager.shared.googleLogin(with: credential, overridingComponents: overridingComponents) { [weak self] result, isNewUser in
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.handleLoginResult(result: result, isNewUser: isNewUser)
            }
        }
    }

    func addObserverToken(_ token: NotificationToken) {
        tokens.append(token)
    }
}

extension UITapGestureRecognizer {

   func didTapAttributedTextInLabel(label: UILabel, inRange targetRange: NSRange) -> Bool {
       guard let attributedText = label.attributedText else { return false }

       let mutableStr = NSMutableAttributedString.init(attributedString: attributedText)
       mutableStr.addAttributes([NSAttributedString.Key.font: label.font!], range: NSRange.init(location: 0, length: attributedText.length))

       // Create instances of NSLayoutManager, NSTextContainer and NSTextStorage
       let layoutManager = NSLayoutManager()
       let textContainer = NSTextContainer(size: CGSize.zero)
       let textStorage = NSTextStorage(attributedString: mutableStr)

       // Configure layoutManager and textStorage
       layoutManager.addTextContainer(textContainer)
       textStorage.addLayoutManager(layoutManager)

       // Configure textContainer
       textContainer.lineFragmentPadding = 0.0
       textContainer.lineBreakMode = label.lineBreakMode
       textContainer.maximumNumberOfLines = label.numberOfLines
       let labelSize = label.bounds.size
       textContainer.size = labelSize

       // Find the tapped character location and compare it to the specified range
       let locationOfTouchInLabel = self.location(in: label)
       let textBoundingBox = layoutManager.usedRect(for: textContainer)
       let textContainerOffset = CGPoint(x: (labelSize.width - textBoundingBox.size.width) * 0.5 - textBoundingBox.origin.x,
                                         y: (labelSize.height - textBoundingBox.size.height) * 0.5 - textBoundingBox.origin.y)
       let locationOfTouchInTextContainer = CGPoint(x: locationOfTouchInLabel.x - textContainerOffset.x,
                                                    y: locationOfTouchInLabel.y - textContainerOffset.y)
       let indexOfCharacter = layoutManager.characterIndex(for: locationOfTouchInTextContainer, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
       return NSLocationInRange(indexOfCharacter, targetRange)
   }

}
