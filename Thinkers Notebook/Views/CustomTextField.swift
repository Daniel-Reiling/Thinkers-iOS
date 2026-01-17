//
//  CustomTextField.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 31/03/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class CustomTextField: UITextField {
    private let divider = Divider()

    init() {
        super.init(frame: .zero)
        addSubview(divider)
        divider.addConstraint(fromLeft: 0, toRight: 0)
        divider.addConstraintFromBottom(0)
        divider.addConstraintHeight(1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
