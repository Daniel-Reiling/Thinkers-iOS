//
//  LoginEmailViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 30/03/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class LoginEmailViewController: BaseOnboardingViewController {
    private let email: String
    private let name: String

    override var titleValue: String {
        let first = name.components(separatedBy: .whitespaces).first ?? name
        return "\(Strings.welcomeBack)\n\(first)"
    }

    override var descriptionValue: String {
        Strings.enterYourPasswordBelowToAccessYourAccount
    }

    override var textFieldPlaceholderValue: String {
        Strings.password
    }
    
    override var textFieldContentType: UITextContentType? {
        .password
    }

    override var bottomButtonValue: String {
        Strings.login
    }

    override var needsSecureValue: Bool {
        true
    }
    
    override var shouldPresentMiddleButton: Bool {
        true
    }
    
    override var middleButtonValue: String? {
        Strings.forgotPassword
    }

    init(email: String, name: String) {
        self.email = email
        self.name = name
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        bottomButtonAction = { [weak self] button in
            guard let self = self, let password = self.textFieldValue else { return }
            let loadingButton = button as? LoadingButton
            loadingButton?.isIndicatorVisible = true
            let email = self.email.trimmingCharacters(in: .whitespaces)
            AuthenticationManager.shared.loginUser(withEmail: email, andPassword: password) { result, _  in
                switch result {
                case .success(let user):
                    print(user)

                case .failure(let error):
                    print(error.localizedDescription)
                    self.shakeTextField()
                }
                NotificationCenter.default.post(name: .userLoggedInNotification, object: result, userInfo: nil)
                loadingButton?.isIndicatorVisible = false
            }
        }
    }
    
    override func middleButtonAction(_ button: UIButton) {
        let resetPasswordVC = ForgotPasswordViewController(email: email)
        navigationController?.pushViewController(resetPasswordVC, animated: true)
    }
}
