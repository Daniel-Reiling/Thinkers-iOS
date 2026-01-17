//
//  InitialEmailViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 30/03/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import FirebaseAuth

final class InitialEmailViewController: BaseOnboardingViewController {
    
    override var titleValue: String {
        Strings.letSGetStarted
    }

    override var descriptionValue: String {
        Strings.signUpOrLoginAndStartScanningYourNotes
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
    
    override var bottomButtonEnabled: Bool {
        textFieldValue?.isValidEmail() == true
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        bottomButtonAction = { [weak self] button in
            guard
                let self = self,
                let email = self.textFieldValue?.trimmingCharacters(in: .whitespaces)
                else { return }
            let loadingButton = button as? LoadingButton
            loadingButton?.isIndicatorVisible = true
            AuthenticationManager.shared.fetchSignInMethods(for: email) { result in
                switch result {
                case .success(let providers):
                    let navigationVC = self.navigationController
                    if providers.isEmpty {
                        let emailVC = SingupViewController(email: email)
                        navigationVC?.pushViewController(emailVC, animated: true)
                        loadingButton?.isIndicatorVisible = false
                    } else if providers.contains(EmailAuthProviderID) {
                        self.getNameOnAccount(with: email, button: loadingButton)
                    } else {
                        self.alreadyAssociated(with: providers)
                        loadingButton?.isIndicatorVisible = false
                    }
                case .failure(let error):
                    print(error.localizedDescription)
                    loadingButton?.isIndicatorVisible = false
                }
            }
        }
    }
  
    private func getNameOnAccount(with email: String, button: LoadingButton?) {
        AuthenticationManager.shared.retrieveNameOnAccount(with: email) { [weak self] result in
            guard let self = self else { return }
            button?.isIndicatorVisible = false
            
            switch result {
            case .success(let name):
                let loginVC = LoginEmailViewController(email: email, name: name)
                self.navigationController?.pushViewController(loginVC, animated: true)
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }

    private func alreadyAssociated(with providers: [String]) {
        let value = providers.joined(separator: ", ")
        let alert = UIAlertController.alert(
            title: Strings.errorProviders(value),
            message: Strings.pleaseGoBackAndLoginWithIt
        )
        alert.addAction(title: Strings.ok, style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }
        present(alert, animated: true, completion: nil)
    }
}
