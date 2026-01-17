//
//  SignInOptionTypeButton.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 09/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class SignInOptionTypeButton: UIButton {
    let label = UILabel()
    let image = UIImageView()
    
    init(title: String, asset: ImageAsset, color: UIColor) {
        super.init(frame: .zero)
        
        addSubview(label)
        backgroundColor = .white
        label.addConstraintCenteringX()
        label.addConstraintFromTop(0)
        label.addConstraintFromBottom(0)
        label.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        label.textColor = color
        label.text = title
        imageView?.image = asset.image
        layer.cornerRadius = 4
        layer.applySketchShadow()
        
        addSubview(image)
        image.image = asset.image
        image.tintColor = color
        image.addConstraintWidth(14, height: 14)
        image.addConstraintCenteringY(label, offset: 0)
        image.addConstraintFromViewLeft(label, distance: 6)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: 44)
    }
}
