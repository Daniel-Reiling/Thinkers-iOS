//
//  BaseNibView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 22/05/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

public class BaseNibView: UIView {
	@IBOutlet var contentView: UIView!

	var nibName: String {
		return String(describing: type(of: self))
	}
	
	var nibBundle: Bundle {
		return Bundle(for: type(of: self))
	}
	
	var nib: UINib {
		return UINib(nibName: self.nibName, bundle: self.nibBundle)
	}
	
	private var shouldAwakeFromNib: Bool = true
	
	override init(frame: CGRect) {
		super.init(frame: frame)
		self.createFromNib()
	}
	
	required public init?(coder aDecoder: NSCoder) {
		super.init(coder: aDecoder)
	}
	
	override public func awakeFromNib() {
		super.awakeFromNib()
		
		self.shouldAwakeFromNib = false
		self.createFromNib()
	}
	
	private func createFromNib() {
		if self.contentView == nil {
			return
		}
		
		self.nib.instantiate(withOwner: self, options: nil)
		assert(self.contentView != nil, "contentView is nil. Did you forgot to link it in IB?")
		
		if self.shouldAwakeFromNib {
			self.awakeFromNib()
		}

		self.contentView.translatesAutoresizingMaskIntoConstraints = false
		self.addSubview(self.contentView)

		self.contentView.topAnchor.constraint(equalTo: self.topAnchor).isActive = true
		self.contentView.bottomAnchor.constraint(equalTo: self.bottomAnchor).isActive = true
		self.contentView.leftAnchor.constraint(equalTo: self.leftAnchor).isActive = true
		self.contentView.rightAnchor.constraint(equalTo: self.rightAnchor).isActive = true
	}
}
