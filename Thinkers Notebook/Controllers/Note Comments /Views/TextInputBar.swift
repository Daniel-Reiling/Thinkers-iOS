//
//  TextInputBar.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 16/06/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class InputAccessoryView: UIView {
    weak private(set) var keyboardViewProxy: UIView?
}

class TextInputBar: UIToolbar {
    
    private var _inputAccessoryView: InputAccessoryView?
    override var inputAccessoryView: InputAccessoryView? {
        get { _inputAccessoryView }
        set { _inputAccessoryView = newValue }
    }
    
    override init(frame: CGRect) {
        self.contentInset = UIEdgeInsets.init(top: 5.0, left: 8.0, bottom: 5.0, right: 8.0)
        self.editing = false
        self.autoHideRightButton = false
        self.maxCharCount = 250
        super.init(frame: frame)
        self.commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        self.contentInset = UIEdgeInsets.init(top: 5.0, left: 8.0, bottom: 5.0, right: 8.0)
        self.autoHideRightButton = false
        self.editing = false
        self.maxCharCount = 250
        super.init(coder: aDecoder)
        self.commonInit()
    }
    
    lazy var textView: InputTextView = {
        let textView = InputTextView()
        textView.translatesAutoresizingMaskIntoConstraints = false
        textView.font = UIFont.systemFont(ofSize: 15.0)
        textView.autocapitalizationType = .sentences
        textView.keyboardType = .twitter
        textView.autocorrectionType = UITextAutocorrectionType.no
        textView.enablesReturnKeyAutomatically = true
        textView.scrollIndicatorInsets = UIEdgeInsets.init(top: 0.0, left: -1.0, bottom: 0.0, right: 1.0)
        textView.textContainerInset = UIEdgeInsets.init(top: 8.0, left: 4.0, bottom: 8.0, right: 32.0)
        textView.layer.cornerRadius = 16.0
        textView.backgroundColor = UIColor.colorWithHex(0x787880, alpha: 0.16)
        return textView
    }()
    
    lazy var userImageView = UserImageView.init(image: nil)
    
    lazy var leftButton: UIButton = {
        let leftButton = UIButton(type: .custom)
        leftButton.translatesAutoresizingMaskIntoConstraints = false
        leftButton.tintColor = UIColor.colorWithHex(0xc8c8cd)
        
        leftButton.addSubview(userImageView)
        userImageView.addConstraintFill()
        userImageView.addConstraintWidth(32, height: 32)
        
        return leftButton
    }()
    
    lazy var rightButton: SendButton = {
        let rightButton = SendButton(type: .custom)
        rightButton.translatesAutoresizingMaskIntoConstraints = false
        rightButton.titleLabel?.font = UIFont.systemFont(ofSize: 15.0)
        rightButton.isEnabled = false
        rightButton.setTitleColor(.white, for: UIControl.State())
        rightButton.setImage(SFSymbol.paperplaneFill, for: .normal, configuration: .init(pointSize: 18))
        rightButton.enabledTintColor = .white
        rightButton.disabledTintColor = UIColor.colorWithHex(0xAEAEB2)
        rightButton.tintColor = rightButton.disabledTintColor
        rightButton.enabledBackgroundColor = UIColor.primaryColor
        rightButton.disabledBackgroundColor = .clear
        rightButton.layer.cornerRadius = 15.0
        rightButton.clipsToBounds = true
        
        return rightButton
    }()
    
    lazy var editorTitle: UILabel = {
        let editorTitle = UILabel()
        editorTitle.translatesAutoresizingMaskIntoConstraints = false
        editorTitle.text = NSLocalizedString("Edit message", comment: "")
        editorTitle.textAlignment = .center
        editorTitle.backgroundColor = UIColor.clear
        editorTitle.font = UIFont.boldSystemFont(ofSize: 15.0)
        return editorTitle
    }()
    
    lazy var editorLeftButton: UIButton = {
        let editorLeftButton = UIButton(type: .system)
        editorLeftButton.translatesAutoresizingMaskIntoConstraints = false
        editorLeftButton.contentHorizontalAlignment = .left
        editorLeftButton.titleLabel!.font = UIFont.systemFont(ofSize: 15.0)
        editorLeftButton.setTitle(NSLocalizedString("Cancel", comment: ""), for: UIControl.State())
        
        return editorLeftButton
    }()
    
    lazy var editorRightButton: UIButton = {
        let editorRightButton = UIButton(type: .system)
        editorRightButton.translatesAutoresizingMaskIntoConstraints = false
        editorRightButton.contentHorizontalAlignment = .right
        editorRightButton.titleLabel!.font = UIFont.boldSystemFont(ofSize: 15.0)
        editorRightButton.isEnabled = false
        editorRightButton.setTitle(NSLocalizedString("Save", comment: ""), for: UIControl.State())
        
        return editorRightButton
    }()
    
    lazy var charCountLabel: UILabel = {
        let charCountLabel = UILabel()
        charCountLabel.translatesAutoresizingMaskIntoConstraints = false
        charCountLabel.backgroundColor = UIColor.clear
        charCountLabel.textAlignment = .right
        charCountLabel.font = UIFont.systemFont(ofSize: 11.0)
        charCountLabel.isHidden = true
        
        return charCountLabel
    }()
    
    lazy var editorContentView: UIView = {
        let editorContentView = UIView()
        editorContentView.translatesAutoresizingMaskIntoConstraints = false
        editorContentView.backgroundColor = UIColor(white: 0, alpha: 0.8)
        editorContentView.clipsToBounds = true
        editorContentView.isHidden = true
        
        editorContentView.addSubview(self.editorTitle)
        editorContentView.addSubview(self.editorLeftButton)
        editorContentView.addSubview(self.editorRightButton)
        
        let views = ["label": self.editorTitle,
                     "leftButton": self.editorLeftButton,
                     "rightButton": self.editorRightButton] as [String: Any]
        
        let metrics = ["left": self.contentInset.left,
                       "right": self.contentInset.right
        ]
        
        editorContentView.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "H:|-(left)-[leftButton(60)]-(left)-[label(>=0)]-(right)-[rightButton(60)]-(<=right)-|", options: NSLayoutConstraint.FormatOptions(rawValue: 0), metrics: metrics, views: views))
        editorContentView.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "V:|[leftButton]|", options: NSLayoutConstraint.FormatOptions(rawValue: 0), metrics: metrics, views: views))
        editorContentView.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "V:|[rightButton]|", options: NSLayoutConstraint.FormatOptions(rawValue: 0), metrics: metrics, views: views))
        editorContentView.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "V:|[label]|", options: NSLayoutConstraint.FormatOptions(rawValue: 0), metrics: metrics, views: views))
        
        return editorContentView
    }()
    
    var autoHideRightButton: Bool
    var contentInset: UIEdgeInsets
    var editorContentViewHeight: Float?
    var maxCharCount: Int
    
    fileprivate(set) var editing: Bool
    
    fileprivate var leftButtonWidthConstraint: NSLayoutConstraint?
    fileprivate var leftButtonHeightConstraint: NSLayoutConstraint?
    fileprivate var leftMarginWidthConstraint: NSLayoutConstraint?
    fileprivate var bottomMarginWidthConstraint: NSLayoutConstraint?
    fileprivate var rightButtonWidthConstraint: NSLayoutConstraint?
    fileprivate var rightMarginWidthConstraint: NSLayoutConstraint?
    fileprivate var editorContentViewHeightConstraint: NSLayoutConstraint?
    
    func commonInit() {
        autoHideRightButton = false
        editorContentViewHeight = 38.0
        contentInset = UIEdgeInsets.init(top: 5.0, left: 16.0, bottom: 5.0, right: 8.0)
        layoutSubviews()
        
        addSubview(leftButton)
        addSubview(textView)
        addSubview(rightButton)
        addSubview(charCountLabel)
        addSubview(editorContentView)
        
        setupViewConstraints()
        updateConstraintsConstants()
    }
    
    override func layoutIfNeeded() {
        if self.constraints.count == 0 {
            return
        }
        
        self.updateConstraintsConstants()
        super.layoutIfNeeded()
    }
    
    override func becomeFirstResponder() -> Bool {
        self.textView.becomeFirstResponder()
    }
    
    func setupViewConstraints() {

        self.leftButton.sizeToFit()
        self.rightButton.sizeToFit()
        
        let leftVerMargin = (self.intrinsicContentSize.height - self.leftButton.frame.height) / 2.0
        
        let views: [String: AnyObject] = ["textView": self.textView, "leftButton": self.leftButton, "rightButton": self.rightButton, "contentView": self.editorContentView, "charCountLabel": self.charCountLabel]
        
        let metrics = ["top": contentInset.top,
                       "bottom": contentInset.bottom,
                       "left": contentInset.left,
                       "right": contentInset.right,
                       "leftVerMargin": leftVerMargin,
                       "minTextViewHeight": textView.intrinsicContentSize.height
        ]
        
        addConstraints(NSLayoutConstraint.constraints(
            withVisualFormat: "H:|-(left)-[leftButton(0)]-(<=left)-[textView]-(16)-|",
            options: NSLayoutConstraint.FormatOptions(rawValue: 0),
            metrics: metrics,
            views: views)
        )
        addConstraints(NSLayoutConstraint.constraints(
            withVisualFormat: "V:|-(>=0)-[leftButton(0)]-(0@750)-|",
            options: NSLayoutConstraint.FormatOptions(rawValue: 0), metrics: metrics, views: views)
        )
        addConstraints(NSLayoutConstraint.constraints(
            withVisualFormat: "H:|-(left@250)-[charCountLabel(<=50@1000)]-(right@750)-|",
            options: NSLayoutConstraint.FormatOptions(rawValue: 0),
            metrics: metrics,
            views: views)
        )
        addConstraints(NSLayoutConstraint.constraints(
            withVisualFormat: "V:|-0-[contentView(0)]-(<=top)-[textView(minTextViewHeight@250)]-(bottom)-|",
            options: NSLayoutConstraint.FormatOptions(rawValue: 0),
            metrics: metrics,
            views: views)
        )
        addConstraints(NSLayoutConstraint.constraints(
            withVisualFormat: "H:|[contentView]|",
            options: NSLayoutConstraint.FormatOptions(rawValue: 0),
            metrics: metrics,
            views: views)
        )
        rightButton.addConstraintFromViewRight(textView, distance: -32)
        rightButton.addConstraintWidth(30, height: 30)
        rightButton.addConstraintFromViewBottom(textView, distance: -32)
        
        // 1.
        self.editorContentViewHeightConstraint = self.constraintForAttribute(.height, firstItem: self.editorContentView, secondItem: nil)
        
        // 2.
        self.leftButtonHeightConstraint = self.constraintForAttribute(.height, firstItem: self.leftButton, secondItem: nil)
        self.leftButtonWidthConstraint = self.constraintForAttribute(.width, firstItem: self.leftButton, secondItem: nil)
        
        // 3.
        self.leftMarginWidthConstraint = self.constraintsForAttribute(.leading).first
        self.bottomMarginWidthConstraint = self.constraintForAttribute(.bottom, firstItem: self, secondItem: self.leftButton)
        
        // 4.
        self.rightButtonWidthConstraint = self.constraintForAttribute(.width, firstItem: self.rightButton, secondItem: nil)
        self.rightMarginWidthConstraint = self.constraintsForAttribute(.trailing).first
    }
    
    func updateConstraintsConstants() {
        let zero: CGFloat = 0.0
        
        if self.editing {
            self.editorContentViewHeightConstraint?.constant = CGFloat(self.editorContentViewHeight!)
            self.leftButtonWidthConstraint?.constant = zero
            self.leftButtonHeightConstraint?.constant = zero
            self.leftMarginWidthConstraint?.constant = zero
            self.bottomMarginWidthConstraint?.constant = zero
            self.rightButtonWidthConstraint?.constant = zero
            self.rightMarginWidthConstraint?.constant = zero
        } else {
            self.editorContentViewHeightConstraint?.constant = zero
            
            let leftButtonSize = self.leftButton.image(for: self.leftButton.state)?.size ?? CGSize(width: 32, height: 32)
            
            if leftButtonSize.width > 0 {
                self.leftButtonHeightConstraint?.constant = leftButtonSize.height.rounded()
                self.bottomMarginWidthConstraint?.constant = CGFloat(roundf(Float((self.intrinsicContentSize.height - leftButtonSize.height)))) / 2.0
                self.leftButtonWidthConstraint?.constant = leftButtonSize.width.rounded()
                self.leftMarginWidthConstraint?.constant = (leftButtonSize.width > 0) ? self.contentInset.left : zero
            }
            
            self.rightButtonWidthConstraint?.constant = self.appropriateRightButtonWidth()
            self.rightMarginWidthConstraint?.constant = self.appropriateRightButtonMargin()
        }
    }
    
    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: 44.0)
    }
    
    func appropriateRightButtonWidth() -> CGFloat {
        
        if self.autoHideRightButton {
            if self.textView.text.count == 0 {
                return 0.0
            }
        }
        
        return 30.0
    }
    
    func appropriateRightButtonMargin() -> CGFloat {
        if self.autoHideRightButton {
            if self.textView.text.count == 0 {
                return 0.0
            }
        }
        
        return self.contentInset.right
    }
    
    func defaultNumberOfLines() -> Int {
        if UIDevice.current.userInterfaceIdiom == .pad {
            return 8
        } else {
            return 6
        }
    }
    
    func limitExceed() -> Bool {
        let text = self.textView.text.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        if self.maxCharCount > 0 && text.count > self.maxCharCount {
            return true
        }
        
        return false
    }
}

extension UIColor {
    class func colorWithHex(_ hex: Int) -> UIColor {
        return self.init(
            red: CGFloat((hex >> 16) & 0xff) / 255.0,
            green: CGFloat((hex >> 08) & 0xff) / 255.0,
            blue: CGFloat((hex >> 00) & 0xff) / 255.0,
            alpha: 1.0
        )
    }
    
    class func colorWithHex(_ hex: Int, alpha: Float) -> UIColor {
        return self.init(
            red: CGFloat((hex >> 16) & 0xff) / 255.0,
            green: CGFloat((hex >> 08) & 0xff) / 255.0,
            blue: CGFloat((hex >> 00) & 0xff) / 255.0,
            alpha: CGFloat(alpha)
        )
    }
}

class SendButton: UIButton {
    var enabledTintColor: UIColor?
    var disabledTintColor: UIColor?
    
    var enabledBackgroundColor: UIColor?
    var disabledBackgroundColor: UIColor?
    
    override var isEnabled: Bool {
        didSet {
            tintColor = isEnabled ? enabledTintColor : disabledTintColor
            backgroundColor = isEnabled ? enabledBackgroundColor : disabledBackgroundColor
        }
    }
}
