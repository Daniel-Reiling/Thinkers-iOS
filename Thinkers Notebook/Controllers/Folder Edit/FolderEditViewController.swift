//
//  FolderEditViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 2/27/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Firebase
import UIKit
import UnsplashPhotoPicker
import Kingfisher

class FolderEditViewController: UITableViewController {

    enum Constants {
        static let nameTextViewTableViewCellID = "NameTextViewTableViewCellID"
    }

    struct FolderEditSection {

        enum RowType {
            case folderBackground
            case name
            case publicToggle
            case description
        }

        var title: String?
        var rows: [RowType]
    }

    // MARK: - Private Properties
    private lazy var actionButton: UIBarButtonItem = {
        let actionButton = UIBarButtonItem(title: Strings.FolderEdit.create, style: .done, target: self, action: #selector(onDone))
        return actionButton
    }()

    // MARK: - Private Properties
    private var sections: [FolderEditSection] = []
    private var folderToEdit: ThinkersFolder?
    private var parentFolderIDForNewFolder: String?
    private weak var nameTextField: UITextField?
    private weak var backgroundImageView: BackgroundImageView?
    private weak var sharedSwitch: UISwitch?
    private weak var descriptionTextView: UITextView?

    // MARK: - Initializers
    init(folderToEdit: ThinkersFolder? = nil, parentFolderID: String? = nil) {
        self.folderToEdit = folderToEdit
        self.parentFolderIDForNewFolder = parentFolderID
        super.init(style: .plain)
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
    }

    // MARK: - Private Methods
    private func setupNavbar() {
        navigationItem.title = (folderToEdit == nil) ? Strings.FolderEdit.newFoler : Strings.FolderEdit.editFoler
        actionButton.title = (folderToEdit == nil) ? Strings.FolderEdit.create : Strings.FolderEdit.update

        let cancelBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(onCancel))
        navigationItem.leftBarButtonItem = cancelBarButtonItem
        navigationItem.rightBarButtonItem = actionButton
    }

    private func setupTableView() {
        tableView.allowsSelection = false
        tableView.tableFooterView = UIView()

        tableView.register(FolderBackgroundTableViewCell.self, forCellReuseIdentifier: FolderBackgroundTableViewCell.reuseIdentifier)
        tableView.register(TextFieldTableViewCell.self, forCellReuseIdentifier: Constants.nameTextViewTableViewCellID)
        tableView.register(FolderPublicToggleTableViewCell.self, forCellReuseIdentifier: FolderPublicToggleTableViewCell.reuseIdentifier)
        tableView.register(FolderDescriptionTableViewCell.self, forCellReuseIdentifier: FolderDescriptionTableViewCell.reuseIdentifier)
    }

    private func updateUI() {
        var newSections: [FolderEditSection] = []
        newSections.append(FolderEditSection(title: nil, rows: [.folderBackground, .name, .publicToggle, .description]))
        self.sections = newSections
    }

    private func displayImageOptions() {

        let optionsController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        let unsplashOption = UIAlertAction(title: Strings.FolderEdit.unsplash, style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.openUnsplashImagePicker()
        }
        let captureOption = UIAlertAction(title: Strings.FolderEdit.takeImage, style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.openCamera()
        }
        let cameraRollOption = UIAlertAction(title: Strings.FolderEdit.chooseImage, style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.openCameraRoll()
        }
        let cancelOption = UIAlertAction(title: Strings.FolderEdit.cancel, style: .cancel, handler: nil)
        optionsController.addAction(unsplashOption)
        optionsController.addAction(captureOption)
        optionsController.addAction(cameraRollOption)
        optionsController.addAction(cancelOption)
        present(optionsController, animated: true, completion: nil)
    }

    private func openUnsplashImagePicker() {
        let picker = UnsplashPhotoPickerConfiguration(accessKey: GlobalConstants.Unsplash.accessKey,
                                                      secretKey: GlobalConstants.Unsplash.secretKey)
        let pickerViewController = UnsplashPhotoPicker(configuration: picker)
        pickerViewController.photoPickerDelegate = self
        show(pickerViewController, sender: nil)
    }

    private func openCamera() {
        ImagePickerController.shared.captureImageFromController(self, fromSource: .camera, allowsEditing: true) { [weak self] (picker, pickerResult) in
            picker.dismiss(animated: true, completion: nil)

            guard let self = self else { return  }

            switch pickerResult {
            case .success(let image):
                guard let folderBackgroundView = (self.tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? FolderBackgroundTableViewCell)?.backgroundImageView else { return }
                Server.update.uploadFolderBackgroundImage(image) { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let urlString):
                        folderBackgroundView.setImage(withURL: urlString)
                        self.validateInputs()
                    case .failure:
                        ErrorManager.shared.displayError(from: self, message: "Could not upload image for folder.")
                    }
                }
            case .failure(let error):
                
                // Ignore displaying error when user cancels selection
                if let captureError = error as? ImagePickerController.CaptureError, captureError == .cancelled {
                    return
                }
                
                ErrorManager.shared.displayError(from: self, message: "Could not upload image for folder.")
            }
        }
    }

    private func openCameraRoll() {
        ImagePickerController.shared.captureImageFromController(self, fromSource: .library, allowsEditing: true) { [weak self] (picker, pickerResult) in
            picker.dismiss(animated: true, completion: nil)

            guard let self = self else { return  }

            switch pickerResult {
            case .success(let image):
                guard let folderBackgroundView = (self.tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? FolderBackgroundTableViewCell)?.backgroundImageView else { return }
                Server.update.uploadFolderBackgroundImage(image) { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let urlString):
                        folderBackgroundView.setImage(withURL: urlString)
                        self.validateInputs()
                    case .failure:
                        ErrorManager.shared.displayError(from: self, message: "Could not upload image for folder.")
                    }
                }
            case .failure(let error):

                // Ignore displaying error when user cancels selection
                if let captureError = error as? ImagePickerController.CaptureError, captureError == .cancelled {
                    return
                }

                ErrorManager.shared.displayError(from: self, message: "Could not upload image for folder.")
            }
        }
    }

    private func validateInputs() {
        actionButton.isEnabled = true
    }

    // MARK: - Handlers
    @objc func onCancel() {
        self.dismiss(animated: true, completion: nil)
    }

    @objc func onDone() {

        // Collect information
        guard let folderBackground = backgroundImageView else { return }
        guard let isShared = sharedSwitch?.isOn else { return }
        guard let folderDescription = descriptionTextView?.text else { return }

        // Calculate folder name
        var folderName: String
        if let editingFolder = folderToEdit {
            if let enteredText = nameTextField?.text, enteredText != "" {
                folderName = enteredText
            } else {
                folderName = "\(editingFolder.created.readableDateDisplayShort) Folder"
            }
        } else {
            if let enteredText = nameTextField?.text, enteredText != "" {
                folderName = enteredText
            } else {
                folderName = "\(Date().readableDateDisplayShort) Folder"
            }
        }

        // Validate all data meets requirements
        var folderColor = folderBackground.folderColor
        let folderURL = folderBackground.folderImageURL

        if folderColor == nil && folderURL == nil {
            folderColor = FolderColor.defaultFolderColor()
        }

        // Either update or create new folder
        if var editingFolder = folderToEdit {
            editingFolder.backgroundColor = folderBackground.folderColor
            editingFolder.backgroundImageURL = folderBackground.folderImageURL
            editingFolder.name = folderName
            editingFolder.isShared = isShared
            editingFolder.description = folderDescription
            Server.update.updateFolder(editingFolder)
        } else {
            let newFolder = ThinkersFolder(documentID: "",
                                           parentID: self.parentFolderIDForNewFolder,
                                           userID: UserManager.userID,
                                           name: folderName,
                                           description: folderDescription,
                                           itemCount: 0,
                                           created: Date(),
                                           lastAccessed: Date(),
                                           backgroundColor: folderColor,
                                           backgroundImageURL: folderURL,
                                           isShared: isShared)
            Server.update.addFolder(newFolder)
            Logger.event(.folderCreated)
        }

        // Return
        self.dismiss(animated: true, completion: nil)
    }
}

// MARK: - UITableViewDataSource
extension FolderEditViewController {

    override func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sections[section].rows.count
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch sections[indexPath.section].rows[indexPath.row] {
        case .folderBackground: return 230.0
        case .description: return 200.0
        default: return 44.0
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch sections[indexPath.section].rows[indexPath.row] {
        case .folderBackground:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: FolderBackgroundTableViewCell.reuseIdentifier) as? FolderBackgroundTableViewCell else { return UITableViewCell() }
            cell.onImageTap = { [weak self] in self?.displayImageOptions() }
            cell.backgroundImageView.onBackgroundUpdated = { [weak self] in self?.validateInputs() }
            if let existingFolder = folderToEdit {
                cell.backgroundImageView.update(withFolder: existingFolder)
            }
            backgroundImageView = cell.backgroundImageView
            return cell
        case .name:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: Constants.nameTextViewTableViewCellID) as? TextFieldTableViewCell else { return UITableViewCell() }

            // Set placeholder for folder
            if let editingFolder = folderToEdit {
                cell.textField.placeholder = "\(editingFolder.created.readableDateDisplayShort) Folder"
            } else {
                cell.textField.placeholder = "\(Date().readableDateDisplayShort) Folder"
            }

            cell.textField.text = folderToEdit?.name
            cell.textField.font = UIFont.preferredFont(for: .headline, weight: .semibold)
            cell.textField.clearButtonMode = .whileEditing
            nameTextField = cell.textField
            cell.textChangedHandler = { [weak self] _ in self?.validateInputs() }
            return cell
        case .publicToggle:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: FolderPublicToggleTableViewCell.reuseIdentifier) as? FolderPublicToggleTableViewCell else { return UITableViewCell() }
            cell.publicToggle.isOn = folderToEdit?.isShared ?? false
            sharedSwitch = cell.publicToggle
            return cell
        case .description:
            guard let cell = tableView.dequeueReusableCell(withIdentifier: FolderDescriptionTableViewCell.reuseIdentifier) as? FolderDescriptionTableViewCell else { return UITableViewCell() }
            cell.separatorInset = UIEdgeInsets(top: 0.0, left: tableView.frame.width, bottom: 0.0, right: 0.0)
            cell.textView.text = folderToEdit?.description
            cell.textView.setPlaceholder(Strings.FolderEdit.enterADescription)
            descriptionTextView = cell.textView
            return cell
        }
    }
}

// MARK: - UnsplashPhotoPickerDelegate
extension FolderEditViewController: UnsplashPhotoPickerDelegate {

    func unsplashPhotoPicker(_ photoPicker: UnsplashPhotoPicker, didSelectPhotos photos: [UnsplashPhoto]) {
        guard let firstPhoto = photos.first, let url = firstPhoto.urls[.regular] else { return }
        guard let folderBackgroundView = (tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? FolderBackgroundTableViewCell)?.backgroundImageView else { return }

        KingfisherManager.shared.retrieveImage(with: url, options: nil, progressBlock: nil, downloadTaskUpdated: nil) { (kfResult) in
            switch kfResult {
            case .success(let imageResult):
                let image = imageResult.image

                let scaledDownImage = ImageTools.downsizeLargeImage(image)

                Server.update.uploadFolderBackgroundImage(scaledDownImage) { [weak self] result in
                    guard let self = self else { return }
                    switch result {
                    case .success(let urlString):
                        folderBackgroundView.setImage(withURL: urlString)
                        self.validateInputs()
                    case .failure:
                        ErrorManager.shared.displayError(from: self, message: "Could not upload image for folder.")
                    }
                }
            case .failure:
                ErrorManager.shared.displayError(from: self, message: "Could not upload image for folder.")
            }
        }

        self.validateInputs()
    }

    func unsplashPhotoPickerDidCancel(_ photoPicker: UnsplashPhotoPicker) {}
}
