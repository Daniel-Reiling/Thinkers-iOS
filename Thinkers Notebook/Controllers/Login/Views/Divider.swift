//
//  Divider.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 01/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class Divider: UIView {
    init() {
        super.init(frame: .zero)
        backgroundColor = UIColor.lightGray.withAlphaComponent(0.5)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 1)
    }
}
