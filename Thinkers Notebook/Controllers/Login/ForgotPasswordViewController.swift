//
//  ForgotPasswordViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 14/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class ForgotPasswordViewController: BaseOnboardingViewController {
    private let email: String
    
    override var titleValue: String {
        Strings.forgotPassword
    }
    
    override var descriptionValue: String {
        Strings.weWillSendAResetPasswordLinkToYourEmail
    }
    
    override var textFieldPlaceholderValue: String {
        Strings.enterYourEmailAddress
    }
    
    override var textFieldContentType: UITextContentType? {
        .emailAddress
    }
    
    override var bottomButtonValue: String {
        Strings.continue
    }
    
    init(email: String) {
        self.email = email
        super.init(nibName: nil, bundle: nil)
        self.textFieldValue = email
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        bottomButtonAction = { [weak self] button in
            guard let self = self else { return }
            self.onBottomButonAction(loadingButton: button as? LoadingButton)
        }
    }
    
    private func onBottomButonAction(loadingButton: LoadingButton?) {
        let authentication = AuthenticationManager.shared
        loadingButton?.isIndicatorVisible = true
        authentication.handlePasswordReset(forEmail: self.email) { error in
            if let error = error {
                self.onError(error)
            } else {
                self.onSuccess()
            }
            loadingButton?.isIndicatorVisible = false
        }
    }
    
    private func onError(_ error: Error) {
        let alert = UIAlertController.alert(
            title: Strings.error,
            message: error.localizedDescription
        )
        alert.addAction(title: Strings.ok, style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }
        present(alert, animated: true, completion: nil)
    }
    
    private func onSuccess() {
        let alert = UIAlertController.alert(
            title: Strings.success,
            message: Strings.passwordResetSuccess
        )
        alert.addAction(title: Strings.ok, style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }
        present(alert, animated: true, completion: nil)
    }
}
