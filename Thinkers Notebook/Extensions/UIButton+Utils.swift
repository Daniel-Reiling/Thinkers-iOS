//
//  UIButton+Utils.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 3/16/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension UIButton {

    func changeImageAnimated(image: UIImage?) {
        guard let imageView = self.imageView, let currentImage = imageView.image, let newImage = image else { return }
        let crossFade = CABasicAnimation(keyPath: "contents")
        crossFade.duration = 0.1
        crossFade.fromValue = currentImage.cgImage
        crossFade.toValue = newImage.cgImage
        crossFade.isRemovedOnCompletion = false
        crossFade.fillMode = CAMediaTimingFillMode.forwards
        imageView.layer.add(crossFade, forKey: "animateContents")
        setImage(image, for: state)
    }

    func setInsets(forContentPadding contentPadding: UIEdgeInsets, imageTitlePadding: CGFloat) {
        self.contentEdgeInsets = UIEdgeInsets(
            top: contentPadding.top,
            left: contentPadding.left,
            bottom: contentPadding.bottom,
            right: contentPadding.right + imageTitlePadding
        )
        self.titleEdgeInsets = UIEdgeInsets(
            top: 0,
            left: imageTitlePadding,
            bottom: 0,
            right: -imageTitlePadding
        )
    }
}

public extension UIButton {
    class func systemButton(with symbol: SFSymbol, target: Any?, action: Selector?) -> Self {
        let symbol = UIImage(systemSymbol: symbol)
        return self.systemButton(with: symbol, target: target, action: action)
    }
    
    func setImage(_ symbol: SFSymbol,
                  for state: UIControl.State,
                  configuration: UIImage.SymbolConfiguration? = nil) {
        
        let symbol = UIImage(systemSymbol: symbol, withConfiguration: configuration)
        self.setImage(symbol, for: state)
    }
}
