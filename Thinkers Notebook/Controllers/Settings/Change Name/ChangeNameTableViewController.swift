//
//  ChangeNameTableViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ChangeNameTableViewController: UITableViewController {

    // MARK: - Private Properties
    private let updateBarButtonItem: UIBarButtonItem = {
        let barButtonItem = UIBarButtonItem(title: Strings.ChangePassword.update, style: .done, target: self, action: #selector(onUpdate))
        barButtonItem.isEnabled = false
        return barButtonItem
    }()

    private let previousName: String?

    // MARK: - Intitializers
    init(previousName: String? = nil) {
        self.previousName = previousName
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
        navigationItem.title = Strings.ChangeName.changeName
        navigationItem.rightBarButtonItem = updateBarButtonItem
    }

    private func setupTableView() {
        self.tableView = UITableView(frame: self.tableView.frame, style: .grouped)
        tableView.allowsSelection = false
        tableView.register(TextFieldTableViewCell.self, forCellReuseIdentifier: TextFieldTableViewCell.reuseIdentifier)
    }

    private func validateInputs() {
        guard let newNameTextField = (tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? TextFieldTableViewCell)?.textField else { return }

        // Check that all three are filled out
        guard let newName = newNameTextField.text else {
            updateBarButtonItem.isEnabled = false
            return
        }

        // Check name is not empty and is not same as previous name
        guard newName != "" else {
            updateBarButtonItem.isEnabled = false
            return
        }

        if let previousName = previousName {
            if newName == previousName {
                updateBarButtonItem.isEnabled = false
                return
            }
        }

        updateBarButtonItem.isEnabled = true
    }

    // MARK: - Handlers
    @objc func onUpdate() {
        guard let newPasswordTextField = (tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? TextFieldTableViewCell)?.textField else { return }

        // Check that all three are filled out
        guard let newName = newPasswordTextField.text else {
            updateBarButtonItem.isEnabled = false
            return
        }

        Server.update.upddateProfileName(newName) { [weak self] (error) in
            guard error == nil else {
                ErrorManager.shared.displayError(from: self)
                return
            }

            let alertController = UIAlertController(title: Strings.ChangeName.success, message: Strings.ChangeName.successMessage, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: Strings.ChangeName.okay, style: .default, handler: { [weak self] (_) in
                self?.navigationController?.popViewController(animated: true)
            }))
            self?.present(alertController, animated: true, completion: nil)
        }
    }
}

// MARK: - UITableViewDataSource
extension ChangeNameTableViewController {

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(withIdentifier: TextFieldTableViewCell.reuseIdentifier) as? TextFieldTableViewCell else {
            return UITableViewCell()
        }

        cell.textField.placeholder = Strings.ChangeName.enterNewName
        cell.textField.text = previousName
        cell.textField.textContentType = .name

        cell.textChangedHandler = { [weak self] _ in
            self?.validateInputs()
        }

        return cell
    }
}
