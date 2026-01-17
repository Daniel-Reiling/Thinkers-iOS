//
//  ReplyingView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 18/06/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

class ReplyingView: UIView {
    
    let label = UILabel()
    let button = UIButton()
    let separator = UIView()
    
    var authorName: String? {
        didSet {
            if let authorName = authorName {
                let firstAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11, weight: .regular)]
                let secondAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11, weight: .semibold)]
                let firstString = NSMutableAttributedString(string: "Replying to ", attributes: firstAttributes)
                let secondString = NSAttributedString(string: "\(authorName)", attributes: secondAttributes)
                
                firstString.append(secondString)
                label.attributedText =  firstString
            } else {
                label.text = nil
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        backgroundColor = .systemBackground
        
        addSubview(label)
        addSubview(button)
        addSubview(separator)
        
        label.addConstraintFromLeft(20)
        label.addConstraintFromTop(0, toBottom: 0)
        label.font = UIFont.systemFont(ofSize: 11)
        
        button.addConstraintFromViewRight(label, distance: 8)
        button.addConstraintFromTop(0, toBottom: 0)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 11, weight: .semibold)
        button.setTitleColor(.secondaryLabel, for: .normal)
        button.setTitle("Cancel", for: .normal)
        
        separator.addConstraintFromTop(0)
        separator.addConstraint(fromLeft: 0, toRight: 0)
        separator.addConstraintHeight(0.2)
        separator.backgroundColor = UIColor.separator
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 30.0)
    }
}
