//
//  InputTextView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 16/06/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

public struct InputTextViewNotificationNames {
    static let TextViewTextWillChangeNotification = "TextViewTextWillChangeNotification"
    static let TextViewContentSizeDidChangeNotification = "TextViewContentSizeDidChangeNotification"
    static let TextViewDidPasteItemNotification = "TextViewDidPasteItemNotification"
    static let TextViewDidShakeNotification = "TextViewDidShakeNotification"
}

public enum PastableMediaTypes: UInt8 {
    case none = 0b1
    case png = 0b10
    case jpeg = 0b100
    case tiff = 0b1000
    case gif = 0b10000
    case mov = 0b100000
    case passbook = 0b1000000
    case images = 0b11111
    case all = 0b111111
}

final class InputTextView: UITextView {
    
    var maxNumberOfLines: Int = 5
    
    var pastableMediaTypes: PastableMediaTypes
    
    var didNotResignFirstResponder: Bool?
    var loupeVisible: Bool?
    var isTypingSuggestionEnabled: Bool?
    var undoManagerEnabled: Bool?
    
    var verticalMoveDirection: UITextLayoutDirection
    var verticalMoveStartCaretRect: CGRect?
    var verticalMoveLastCaret: CGRect?
    
    var didFlashScrollIndicators: Bool?
    
    var placeholderColor: UIColor {
        get {
            return self.placeholderLabel.textColor
        }
        set {
            self.placeholderLabel.textColor = newValue
        }
    }
    
    var numberOfLines: Int {
        return Int((self.contentSize.height / (self.font?.lineHeight)!))
    }
    
    var didBecomeFirstResponder: (() -> Void)?
    
    override func becomeFirstResponder() -> Bool {
        let firstResponder = super.becomeFirstResponder()
        didBecomeFirstResponder?()
        return firstResponder
    }
    
    override var text: String! {
        didSet {
            self.placeholderLabel.isHidden = self.shouldHidePlaceholder()
        }
    }
    
    lazy var placeholderLabel: UILabel = {
        let placeHolderLabel = UILabel()
        placeHolderLabel.clipsToBounds = false
        placeHolderLabel.autoresizesSubviews = false
        placeHolderLabel.numberOfLines = 1
        placeHolderLabel.backgroundColor = UIColor.clear
        placeHolderLabel.textColor = UIColor.lightGray
        placeHolderLabel.isHidden = true
        placeHolderLabel.text = "Add comment..."
        placeHolderLabel.font = UIFont.systemFont(ofSize: 15.0)
        
        self.addSubview(placeHolderLabel)
        
        return placeHolderLabel
    }()
    
    required init?(coder: NSCoder) {
        self.pastableMediaTypes = .none
        self.verticalMoveDirection = .right
        super.init(coder: coder)
        self.commonInit()
    }
    
    required init() {
        self.pastableMediaTypes = .none
        self.verticalMoveDirection = .right
        super.init(frame: CGRect.zero, textContainer: nil)
        self.commonInit()
    }
    
    func commonInit() {
        self.placeholderColor = UIColor.lightGray
        self.undoManagerEnabled = true
        self.font = UIFont.systemFont(ofSize: 15.0)
        self.isEditable = true
        self.isSelectable = true
        self.isSelectable = true
        self.isScrollEnabled = true
        self.scrollsToTop = false
        self.isDirectionalLockEnabled = true
        self.dataDetectorTypes = UIDataDetectorTypes()
        self.textColor = UIColor.black
        
        NotificationCenter.default.addObserver(self, selector: #selector(InputTextView.didBeginEditing(_:)), name: UITextView.textDidBeginEditingNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(InputTextView.didChangeText(_:)), name: UITextView.textDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(InputTextView.didEndEditing(_:)), name: UITextView.textDidEndEditingNotification, object: nil)
        
        self.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
        self.addObserver(self, forKeyPath: "text", options: .new, context: nil)
    }
    
    // MARK: Overrides
    
    override var intrinsicContentSize: CGSize {
        return CGSize(width: UIView.noIntrinsicMetric, height: 34.0)
    }
    
    override static var requiresConstraintBasedLayout: Bool {
        return true
    }
    
    override func layoutIfNeeded() {
        super.layoutIfNeeded()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        self.placeholderLabel.isHidden = self.shouldHidePlaceholder()
        guard self.placeholderLabel.isHidden else {
            self.placeholderLabel.frame = self.placeholderRectThatFits(self.bounds)
            self.sendSubviewToBack(self.placeholderLabel)
            
            return
        }
    }
    
    // MARK: Private
    
    func shouldHidePlaceholder() -> Bool {
        if (placeholderLabel.text?.count ?? 0 == 0) || (text?.count ?? 0 > 0) {
            return true
        }
        
        return false
    }
    
    func placeholderRectThatFits(_ bounds: CGRect) -> CGRect {
        var rect = CGRect.zero
        rect.size = self.placeholderLabel.sizeThatFits(bounds.size)
        rect.origin = bounds.inset(by: self.textContainerInset).origin
        
        let padding = self.textContainer.lineFragmentPadding
        rect.origin.x += padding
        
        return rect
    }
    
    // MARK: Notifications
    
    @objc func didBeginEditing(_ notification: Notification) {
        
    }
    
    @objc func didChangeText(_ notification: Notification) {
        if self.placeholderLabel.isHidden != self.shouldHidePlaceholder() {
            self.setNeedsLayout()
        }
    }
    
    @objc func didEndEditing(_ notification: Notification) {
    }
}
