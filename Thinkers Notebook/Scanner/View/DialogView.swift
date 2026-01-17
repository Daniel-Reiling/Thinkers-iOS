//
//  DialogView.swift
//  Scanner
//
//  Created by Daniel Reiling on 12/19/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

import UIKit

class DialogView: UIView {
    // MARK: - IBOutlets
    @IBOutlet var contentView: UIView!
    @IBOutlet weak var dialogLabel: UILabel!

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
        let bundle = Bundle(for: DialogView.self)
        bundle.loadNibNamed("DialogView", owner: self, options: nil)
        addSubview(contentView)
        contentView.frame = self.bounds
        contentView.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        contentView.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        contentView.isOpaque = false
        layer.cornerRadius = 5.0
        layer.masksToBounds = true
    }
}
