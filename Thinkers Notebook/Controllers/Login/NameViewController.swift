//
//  NameViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 15/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class NameViewController: BaseOnboardingViewController {
    private let completion: (String, LoadingButton?) -> Void
    
    override var titleValue: String {
        Strings.whatSYourName
    }
    
    override var descriptionValue: String {
        Strings.yourNameWillBeUsedWhenYouShareNotesWithOthers
    }
    
    override var textFieldPlaceholderValue: String {
        Strings.enterYourFullName
    }
    
    override var textFieldContentType: UITextContentType? {
        .name
    }
    
    override var bottomButtonValue: String {
        Strings.continue
    }
    
    init(completion: @escaping (String, LoadingButton?) -> Void) {
        self.completion = completion
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        bottomButtonAction = { [weak self]  button in
            guard let self = self, let name = self.textFieldValue else { return }
            
            let loadingButton = button as? LoadingButton
            loadingButton?.isIndicatorVisible = true
            self.completion(name, loadingButton)
        }
    }
}
