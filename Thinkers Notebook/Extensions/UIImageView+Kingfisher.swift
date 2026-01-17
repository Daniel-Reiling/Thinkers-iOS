//
//  UIImageView+Kingfisher.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/13/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Kingfisher
import UIKit

extension UIImageView {

    func setImage(with url: String?) {
        guard let url = url else { return }
        guard let imageURL = URL(string: url) else { return }
        kf.setImage(with: imageURL)
    }
}
