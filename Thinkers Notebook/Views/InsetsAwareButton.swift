//
//  PaddedButton.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 07/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class InsetsAwareButton: UIButton {
    override var intrinsicContentSize: CGSize {
        var contentSize = super.intrinsicContentSize
        contentSize.height += titleEdgeInsets.top + titleEdgeInsets.bottom
        contentSize.width += titleEdgeInsets.left + titleEdgeInsets.right
        return contentSize
    }
}
