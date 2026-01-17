//
//  UserImageView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 6/5/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class UserImageView: UIImageView {

    // MARK: - UI
    var initialsLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 16.0, weight: .semibold)
        label.minimumScaleFactor = 0.1
        label.textColor = .white
        return label
    }()

    // MARK: - Initializers
    override init(image: UIImage? = nil) {
        super.init(image: image)

        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIImageView
    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.width / 2
        initialsLabel.font = UIFont.systemFont(ofSize: bounds.width / 2, weight: .semibold)
    }

    // MARK: - Private Methods
    private func setupUI() {
        clipsToBounds = true
        backgroundColor = .secondarySystemFill

        addSubview(initialsLabel)
        initialsLabel.addConstraintFill()

        reset()
    }

    private func reset() {
        backgroundColor = .secondarySystemFill
        contentMode = .scaleAspectFill
        image = nil
        initialsLabel.isHidden = true
    }

    // MARK: - Public Methods
    func configure(imageURL: String? = nil, userName: String? = nil) {

        reset()

        if let imageURL = imageURL, let url = URL(string: imageURL) {
            kf.cancelDownloadTask()
            kf.setImage(with: url)
        } else if let name = userName {
            backgroundColor = .systemOrange
            initialsLabel.isHidden = false

            // Split name into first, last
            let splitName = name.split(separator: Character(" "))
            if splitName.count > 1 {
                let first = splitName.first!
                let second = splitName.last!
                let initials = "\(first.first?.uppercased() ?? "")\(second.first?.uppercased() ?? "")"
                initialsLabel.text = initials
            } else if splitName.count > 0 {
                let first = splitName.first!
                if splitName.count > 1 {
                    let initials = "\(first.first?.uppercased() ?? "")\(first[first.index(first.startIndex, offsetBy: 1)])"
                    initialsLabel.text = initials
                } else {
                    let initials = "\(first.first?.uppercased() ?? "")"
                    initialsLabel.text = initials
                }
            }

            backgroundColor = generateColorFor(text: name)

        } else {
            contentMode = .scaleAspectFit
            image = UIImage(systemSymbol: .personFill)
        }
    }

    func configure(withUser user: ThinkersUser?) {
        configure(imageURL: user?.imageURL, userName: user?.name)
    }
}

func generateColorFor(text: String) -> UIColor {
    var hash = 0
    let colorConstant = 131
    let maxSafeValue = Int.max / colorConstant
    for char in text.unicodeScalars {
        if hash > maxSafeValue {
            hash /= colorConstant
        }
        hash = Int(char.value) + ((hash << 5) - hash)
    }
    let finalHash = abs(hash) % (256*256*256)
    // let color = UIColor(hue:CGFloat(finalHash)/255.0 , saturation: 0.40, brightness: 0.75, alpha: 1.0)
    let color = UIColor(red: CGFloat((finalHash & 0xFF0000) >> 16) / 255.0, green: CGFloat((finalHash & 0xFF00) >> 8) / 255.0, blue: CGFloat((finalHash & 0xFF)) / 255.0, alpha: 1.0)
    return color
}
