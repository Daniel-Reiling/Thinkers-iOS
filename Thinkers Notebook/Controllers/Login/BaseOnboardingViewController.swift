//
//  BaseOnboardingViewController.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 30/03/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

protocol BaseOnboardingViewProtocol {
    var titleValue: String { get }
    var descriptionValue: String { get }
    var textFieldPlaceholderValue: String { get }
    var textFieldValue: String? { get set }
    var textFieldContentType: UITextContentType? { get }
    var bottomButtonValue: String { get }
    var bottomButtonAction: ButtonTappedClosure? { get set }
    var bottomButtonEnabled: Bool { get }
    var needsSecureValue: Bool { get }
    var shouldDismissKeyboardOnTap: Bool { get }
    var shouldPresentMiddleButton: Bool { get }
    var middleButtonValue: String? { get }
    
    func middleButtonAction(_ button: UIButton)
}

extension BaseOnboardingViewProtocol {
    var shouldDismissKeyboardOnTap: Bool { true }
    var shouldPresentMiddleButton: Bool { false }
    var middleButtonValue: String? { nil }
    
    func middleButtonAction(_ button: UIButton) { }
}

class BaseOnboardingViewController: UIViewController, BaseOnboardingViewProtocol {

    private let titleLabel = UILabel()
    private let descirptionLabel = UILabel()
    private let textField = CustomTextField()
    private let bottomButton = LoadingButton()
    private lazy var showHidePassword: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(Asset.hiddenPassword.image, for: .normal)
        button.setImage(Asset.visiblePassword.image, for: .selected)
        return button
    }()
    private lazy var middleButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle(middleButtonValue, for: .normal)
        button.setTitleColor(Asset.orange.color, for: .normal)
        button.contentHorizontalAlignment = .left
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        textField.delegate = self

        view.backgroundColor = UIColor.customSystemBackground
        view.addSubview(bottomButton)
        view.addSubview(titleLabel)
        view.addSubview(descirptionLabel)
        view.addSubview(textField)

        bottomButton.minimalScale = 1.0
        bottomButton.contentView.layer.cornerRadius = 8
        bottomButton.label.text = Strings.continue
        bottomButton.label.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        bottomButton.enabledBackgroundColor = Asset.orange.color
        bottomButton.label.textColor = .white
        bottomButton.isEnabled = bottomButtonEnabled
        bottomButton.setButtonTappedClosure(bottomButtonAction)
        bottomButton.addConstraintHeight(50)
        bottomButton.addConstraint(fromLeft: 16, toRight: 16)
        bottomButton.addConstraintFromBottomSafeArea(constant: -16)

        textField.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        textField.addConstraint(fromLeft: 32, toRight: 32)
        textField.addConstraintCenteringY()
        textField.addConstraintHeight(33)
        textField.tintColor = Asset.customTintControl.color
        textField.textContentType = textFieldContentType
        textField.placeholder = textFieldPlaceholderValue
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = needsSecureValue
        textField.addTarget(self, action: #selector(textFieldValueChanged(sender:)), for: .editingChanged)
        if needsSecureValue {
            textField.rightView = showHidePassword
            textField.rightViewMode = .always
            showHidePassword.add(for: .touchUpInside) { [weak showHidePassword, weak textField] in
                guard let textField = textField, let showHidePassword = showHidePassword else { return }
                showHidePassword.isSelected = !showHidePassword.isSelected
                textField.isSecureTextEntry = !showHidePassword.isSelected
            }
        }

        descirptionLabel.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        descirptionLabel.setText(text: descriptionValue, withKerning: -0.41)
        descirptionLabel.numberOfLines = 0
        descirptionLabel.textColor = Asset.secondaryText.color
        descirptionLabel.addConstraintFromViewTop(textField, distance: 65)
        descirptionLabel.addConstraint(fromLeft: 32, toRight: 32)
        descirptionLabel.addConstraintHeight(44)
        
        if shouldPresentMiddleButton {
            view.addSubview(middleButton)
            middleButton.addConstraintFromViewBottom(descirptionLabel, distance: 16)
            middleButton.addConstraint(fromLeft: 32, toRight: 32)
            middleButton.addTarget(self, action: #selector(middleButtonAction(_:)), for: .touchUpInside)
        }

        titleLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        titleLabel.numberOfLines = 0
        titleLabel.lineBreakMode = .byWordWrapping
        titleLabel.text = titleValue
        titleLabel.textColor = Asset.textColor.color
        titleLabel.addConstraint(fromLeft: 32, toRight: 32)
        titleLabel.addConstraintFromViewTop(descirptionLabel, distance: 16)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if shouldDismissKeyboardOnTap {
            textField.resignFirstResponder()
        }
    }

    public func shakeTextField() {
        textField.shake()
    }

    @objc private func textFieldValueChanged(sender: UITextField) {
        bottomButton.isEnabled = bottomButtonEnabled
    }

    // MARK: BaseOnboardingViewProtocol

    var titleValue: String {
        preconditionFailure("\(#function) needs to be overridden")
    }

    var descriptionValue: String {
        preconditionFailure("\(#function) needs to be overridden")
    }

    var textFieldPlaceholderValue: String {
        preconditionFailure("\(#function) needs to be overridden")
    }

    var textFieldValue: String? {
        get { textField.text }
        set { textField.text = newValue }
    }
    
    var textFieldContentType: UITextContentType? {
        return nil
    }

    var bottomButtonValue: String {
        preconditionFailure("\(#function) needs to be overridden")
    }

    var needsSecureValue: Bool {
        false
    }

    var bottomButtonAction: ButtonTappedClosure? {
        get { bottomButton.buttonTappedClosure }
        set { bottomButton.setButtonTappedClosure(newValue) }
    }
    
    @objc func middleButtonAction(_ button: UIButton) {
    }

    var bottomButtonEnabled: Bool {
        textField.text?.isEmpty == false
    }
    
    var shouldPresentMiddleButton: Bool {
        false
    }
    
    var middleButtonValue: String? {
        nil
    }
}

extension BaseOnboardingViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
