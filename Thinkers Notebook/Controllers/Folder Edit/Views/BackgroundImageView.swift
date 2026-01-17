//
//  BackgroundImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit
import Kingfisher

class BackgroundImageView: UIImageView {

    // MARK: - Public Methods
    var folderColor: FolderColor? = FolderColor.defaultFolderColor()
    var folderImageURL: String?

    var onImageChagneTap: (() -> Void)?
    var onBackgroundUpdated: (() -> Void)?

    // MARK: - Private Properties
    private let colorButton = BlurredBackgroundButton()
    private let imageButton = BlurredBackgroundButton()
    private var buttonStackView: UIStackView!
    private var activitySpinner = UIActivityIndicatorView(style: .medium)

    private var colorPickerView: ColorPickerView?
    private var setColorButton: UIButton?
    private var cancelColorButton: UIButton?

    private var previousImageURL: String?

    // MARK: - Initalizers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setInitialState()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        setInitialState()
    }

    // MARK: - Private Methods
    private func setupUI() {

        backgroundColor = .systemBackground
        contentMode = .scaleAspectFill
        isUserInteractionEnabled = true

        colorButton.setTitle(Strings.FolderEdit.color, for: .normal)
        colorButton.setImage(UIImage(systemSymbol: .paintbrushFill), for: .normal)
        colorButton.setInsets(forContentPadding: UIEdgeInsets(top: 8.0, left: 8.0, bottom: 8.0, right: 8.0), imageTitlePadding: 6.0)
        colorButton.setTitleColor(.white, for: .normal)
        colorButton.tintColor = .white
        colorButton.layer.cornerRadius = 5
        colorButton.addTarget(self, action: #selector(onColorChange), for: .touchUpInside)

        imageButton.setTitle(Strings.FolderEdit.image, for: .normal)
        imageButton.setImage(UIImage(systemSymbol: .photo), for: .normal)
        imageButton.setInsets(forContentPadding: UIEdgeInsets(top: 8.0, left: 8.0, bottom: 8.0, right: 8.0), imageTitlePadding: 6.0)
        imageButton.setTitleColor(.white, for: .normal)
        imageButton.tintColor = .white
        imageButton.layer.cornerRadius = 5
        imageButton.addTarget(self, action: #selector(onImageChange), for: .touchUpInside)

        buttonStackView = UIStackView(arrangedSubviews: [colorButton, imageButton])
        buttonStackView.axis = .horizontal
        buttonStackView.distribution = .equalSpacing
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(buttonStackView)

        activitySpinner.stopAnimating()
        activitySpinner.translatesAutoresizingMaskIntoConstraints = false
        addSubview(activitySpinner)

        NSLayoutConstraint.activate([
            buttonStackView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 10),
            buttonStackView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -10),
            buttonStackView.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -10),

            activitySpinner.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            activitySpinner.centerYAnchor.constraint(equalTo: self.centerYAnchor)
        ])
    }

    private func setInitialState() {
        if let color = folderColor {
            setColor(color: color)
        }
    }

    // MARK: - Public Methods
    func update(withFolder folder: ThinkersFolder) {
        if let imageURL = folder.backgroundImageURL {
            setImage(withURL: imageURL)
        } else if let color = folder.backgroundColor {
            setColor(color: color)
        }
    }

    func setImage(withURL urlString: String) {

        guard let url = URL(string: urlString) else { return }

        let options: [KingfisherOptionsInfoItem] = [
            .transition(.fade(0.3))
        ]

        kf.indicatorType = .activity
        kf.setImage(with: url, placeholder: nil, options: options, progressBlock: nil) { [weak self] (result) in
            guard let self = self else { return }
            switch result {
            case .success(let result):
                self.folderImageURL = urlString
                self.folderColor = nil
                self.image = result.image
                self.backgroundColor = FolderColor.defaultFolderColor().uiColor()
            case .failure(let error):
                Logger.log(level: .error, "Could not set kingfisher image with url: \(error.localizedDescription)")
            }
        }

        backgroundUpdated()
    }

    func setColor(color: FolderColor) {
        self.folderImageURL = nil
        self.folderColor = color
        self.backgroundColor = color.uiColor()
        self.image = nil
        backgroundUpdated()
    }

    func setLoadingState(_ state: Bool) {
        if state {
            activitySpinner.startAnimating()
        } else {
            activitySpinner.stopAnimating()
        }
    }

    // MARK: - Handlers
    @objc func onColorChange() {

        image = nil

        let colorPickerView = ColorPickerView(frame: CGRect(x: 0, y: self.bounds.maxY, width: self.bounds.width, height: 60))
        colorPickerView.selectedColor = folderColor ?? FolderColor.defaultFolderColor()
        colorPickerView.onChanged = { [weak self] newColor in
            guard let self = self else { return }
            self.backgroundColor = newColor.uiColor()
            self.onSetColor()
        }

        colorPickerView.onCancel = { [weak self] in
            self?.onColorChangeCancel()
        }

        addSubview(colorPickerView)

        self.colorPickerView = colorPickerView

        UIView.animate(withDuration: 0.2) {
            self.buttonStackView.transform = self.buttonStackView.transform.translatedBy(x: 0, y: 100)
            colorPickerView.transform = colorPickerView.transform.translatedBy(x: 0, y: -60)
        }
    }

    @objc func onSetColor() {
        guard let newColor = colorPickerView?.selectedColor else { return }
        setColor(color: newColor)
    }

    @objc func onColorChangeCancel() {
        dismissColorPicker()
    }

    private func dismissColorPicker() {

        guard let colorPickerView = self.colorPickerView else { return }

        UIView.animate(withDuration: 0.2, animations: {
            self.buttonStackView.transform = self.buttonStackView.transform.translatedBy(x: 0, y: -100)
            colorPickerView.transform = colorPickerView.transform.translatedBy(x: 0, y: 60)
        }, completion: { _ in
            colorPickerView.removeFromSuperview()
            self.colorPickerView = nil
        })
    }

    @objc func onImageChange() {
        onImageChagneTap?()
    }

    private func backgroundUpdated() {
        onBackgroundUpdated?()
    }
}
