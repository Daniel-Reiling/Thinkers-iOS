//
//  SingupViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 30/03/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class SingupViewController: BaseOnboardingViewController {
    private let email: String
    
    override var titleValue: String {
        Strings.signUpToday
    }
    
    override var descriptionValue: String {
        Strings.chooseAPasswordToCreateANewAccount
    }
    
    override var textFieldPlaceholderValue: String {
        Strings.password
    }
    
    override var textFieldContentType: UITextContentType? {
        .newPassword
    }
    
    override var bottomButtonValue: String {
        Strings.signUp
    }
    
    override var needsSecureValue: Bool {
        true
    }
    
    init(email: String) {
        self.email = email
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        bottomButtonAction = { [weak self] button in
            guard let self = self else { return }
            
            let nameVC = NameViewController { (name, button) in
                self.createUser(with: name, button: button)
            }
            self.navigationController?.pushViewController(nameVC, animated: true)
        }
    }
    
    private func createUser(with name: String, button: LoadingButton?) {
        guard let password = textFieldValue else { return }
        
        let manager = AuthenticationManager.shared
        manager.createUser(name: name, email: email, password: password) { result, _ in
            button?.isIndicatorVisible = false
            NotificationCenter.default.post(name: .userCreatedNotification, object: result, userInfo: nil)
        }
    }
}
