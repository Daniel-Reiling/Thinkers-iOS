//
//  LoadingButton.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 01/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class LoadingButton: PressButton {
    let label = UILabel()
    private let indicator = UIActivityIndicatorView(style: .medium)

    var color = UIColor.red {
        didSet {
            updateColors()
        }
    }

    override var tintColor: UIColor! {
        didSet {
            updateTint()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)

        label.textColor = .white
        label.textAlignment = .center
        contentView.addSubview(label)
        contentView.addSubview(indicator)
        updateColors()
    }

    public required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateColors() {
        indicator.color = .white
        contentView.backgroundColor = color
    }

    private func updateTint() {
        indicator.color = tintColor
        label.textColor = tintColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        label.frame = contentView.bounds
        indicator.frame = contentView.bounds
    }

    var isIndicatorVisible: Bool {
        get {
            indicator.isHidden == false
        }
        
        set {
            indicator.isHidden = !newValue
            label.isHidden = newValue
            if newValue {
                indicator.startAnimating()
            } else {
                indicator.stopAnimating()
            }
        }
    }
}
