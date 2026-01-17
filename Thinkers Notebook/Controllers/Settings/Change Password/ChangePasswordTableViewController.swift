//
//  ChangePasswordTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ChangePasswordTableViewController: UITableViewController {

    // MARK: - Private Properties
    private let updateBarButtonItem: UIBarButtonItem = {
        let barButtonItem = UIBarButtonItem(title: Strings.ChangePassword.update, style: .done, target: self, action: #selector(onUpdate))
        barButtonItem.isEnabled = false
        return barButtonItem
    }()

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
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = Strings.ChangePassword.changePassword
        navigationItem.rightBarButtonItem = updateBarButtonItem
    }

    private func setupTableView() {
        self.tableView = UITableView(frame: self.tableView.frame, style: .grouped)
        tableView.allowsSelection = false
        tableView.register(TextFieldTableViewCell.self, forCellReuseIdentifier: TextFieldTableViewCell.reuseIdentifier)
    }

    private func validateInputs() {
        guard let newPasswordTextField = (tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? TextFieldTableViewCell)?.textField else { return }
        guard let confirmPasswordTextField = (tableView.cellForRow(at: IndexPath(row: 1, section: 0)) as? TextFieldTableViewCell)?.textField else { return }
        guard let oldPasswordTextField = (tableView.cellForRow(at: IndexPath(row: 0, section: 1)) as? TextFieldTableViewCell)?.textField else { return }

        // Check that all three are filled out
        guard let newPassword = newPasswordTextField.text, let confirmPassword = confirmPasswordTextField.text, let oldPassword = oldPasswordTextField.text else {
            updateBarButtonItem.isEnabled = false
            return
        }

        guard newPassword != "", confirmPassword != "", oldPassword != "" else {
            updateBarButtonItem.isEnabled = false
            return
        }

        // Check that new conforms to password standards

        // Check that new and confirm are same
        guard newPassword == confirmPassword else {
            updateBarButtonItem.isEnabled = false
            return
        }

        updateBarButtonItem.isEnabled = true
    }

    // MARK: - Handlers
    @objc func onUpdate() {
        guard let newPasswordTextField = (tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? TextFieldTableViewCell)?.textField else { return }
        guard let oldPasswordTextField = (tableView.cellForRow(at: IndexPath(row: 0, section: 1)) as? TextFieldTableViewCell)?.textField else { return }

        // Check that all three are filled out
        guard let newPassword = newPasswordTextField.text, let oldPassword = oldPasswordTextField.text else {
            updateBarButtonItem.isEnabled = false
            return
        }

        Server.update.updatePassword(newPassword: newPassword, oldPassword: oldPassword) { [weak self] (error) in
            guard error == nil else {
                ErrorManager.shared.displayError(from: self)
                return
            }

            let alertController = UIAlertController(title: Strings.ChangePassword.success, message: Strings.ChangePassword.successMessage, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: Strings.ChangePassword.okay, style: .default, handler: { [weak self] (_) in
                self?.navigationController?.popViewController(animated: true)
            }))
            self?.present(alertController, animated: true, completion: nil)
        }
    }
}

// MARK: - UITableViewDataSource
extension ChangePasswordTableViewController {

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 2
        case 1: return 1
        default: return 0
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(withIdentifier: TextFieldTableViewCell.reuseIdentifier) as? TextFieldTableViewCell else {
            return UITableViewCell()
        }

        switch indexPath.section {
        case 0:
            if indexPath.row == 0 {
                cell.textField.placeholder = Strings.ChangePassword.enterNewPassword
            } else {
                cell.textField.placeholder = Strings.ChangePassword.confirmNewPassword
            }
        case 1:
            cell.textField.placeholder = Strings.ChangePassword.enterOldPassword
        default:
            break
        }

        cell.textField.isSecureTextEntry = true
        cell.textField.textContentType = .password

        cell.textChangedHandler = { [weak self] _ in
            self?.validateInputs()
        }

        return cell
    }
}
