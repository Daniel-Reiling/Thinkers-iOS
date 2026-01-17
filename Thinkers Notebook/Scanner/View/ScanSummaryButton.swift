//
//  ScanSummaryButton.swift
//  Scanner
//
//  Created by Daniel Reiling on 1/24/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ScanSummaryButton: UIButton {

    enum Constants {
        static let countViewSize: CGFloat = 20
    }

    // MARK: - Private Properties
    private var countView: UIView!
    private var countLabel: UILabel!

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        setTitle(nil, for: .normal)
        self.imageView?.layer.cornerRadius = 5.0
        self.imageView?.clipsToBounds = true
        self.imageView?.contentMode = .scaleAspectFill

        addCountView()
    }

    // MARK: - Private Methods
    private func addCountView() {
        let countViewFrame = CGRect(x: bounds.width - (Constants.countViewSize / 2),
                                    y: (Constants.countViewSize / 2) * -1,
                                    width: Constants.countViewSize,
                                    height: Constants.countViewSize)

        let countView = UIView(frame: countViewFrame)
        countView.backgroundColor = .red
        countView.layer.cornerRadius = (Constants.countViewSize / 2)
        countView.clipsToBounds = true

        let countLabel = UILabel(frame: countView.bounds)
        countLabel.textColor = .white
        countLabel.textAlignment = .center
        countLabel.font = UIFont.systemFont(ofSize: 12.0, weight: .semibold)
        countLabel.text = "0"
        countView.addSubview(countLabel)
        self.addSubview(countView)

        self.countView = countView
        self.countLabel = countLabel
    }

    private func update(count: Int) {
        if count <= 0 {
            countLabel.text = "\(0)"
            countView.isHidden = true
        } else {
            countLabel.text = "\(count)"
            countView.isHidden = false
        }
    }

    private func noImage() {

    }

    // MARK: - Public Methods
    func update(withImage image: UIImage?, andCount count: Int) {
        if let image = image {
            setImage(image, for: .normal)
            countLabel.text = "\(count)"
        } else {
            noImage()
        }
    }
}
