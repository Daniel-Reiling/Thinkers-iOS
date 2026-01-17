//
//  SignInOptionsButton.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 09/04/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

final class SignInOptionsButton: UIButton {
    private let topImage = UIImageView(image: Asset.signInOptions.image)
    private let bottomLabel = UILabel()
    
    init(title: String) {
        super.init(frame: .zero)
        bottomLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        bottomLabel.setText(text: title, withKerning: -0.34)
        bottomLabel.textColor = UIColor.darkGray
        bottomLabel.textAlignment = .center
        
        topImage.contentMode = .center
        
        addSubview(topImage)
        addSubview(bottomLabel)
        
        topImage.addConstraint(fromLeft: 0, toRight: 0)
        topImage.addConstraintFromTop(0)
        topImage.addConstraintHeight(16)
        
        bottomLabel.addConstraint(fromLeft: 0, toRight: 0)
        bottomLabel.addConstraintFromViewBottom(topImage, distance: 11)
        bottomLabel.addConstraintFromBottom(0)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var intrinsicContentSize: CGSize {
        return CGSize(width: bottomLabel.intrinsicContentSize.width, height: 43)
    }
}
