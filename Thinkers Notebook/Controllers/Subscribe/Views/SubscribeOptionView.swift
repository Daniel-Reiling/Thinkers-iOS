//
//  SubscribeOptionView.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 02/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class SubscribeOptionView: UIView {

    // MARK: - UI
    lazy var button: SubscribeLoadingButton = {
        let button = SubscribeLoadingButton()
        button.titleLabel?.font = UIFont.preferredFont(for: .headline, weight: .semibold)
        button.tintColor = .white
        button.backgroundColor = .primaryColor
        button.addConstraintHeight(50)
        button.layer.cornerRadius = 8
        button.addTarget(self, action: #selector(onButtonSelected), for: .touchUpInside)
        return button
    }()

    lazy var label: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(for: .subheadline, weight: .semibold)
        label.textColor = .primaryColor
        label.textAlignment = .center
        return label
    }()

    // MARK: - Public Properties
    var onButtonClick: ((String) -> Void)?

    // MARK: - Private Properties
    private var titleValue: String
    private var descriptionValue: String?
    private var isHighlighted: Bool

    // MARK: - Initializers
    init(title: String, description: String? = nil, isHighlighted: Bool) {

        titleValue = title

        if description != title {
            descriptionValue = description
        }

        self.isHighlighted = isHighlighted

        super.init(frame: CGRect.zero)

        setupUI()
        setData()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupUI() {

        let stackView = UIStackView(arrangedSubviews: [button])
        stackView.axis = .vertical
        stackView.spacing = 10

        addSubview(stackView)
        stackView.addConstraintFill()

        if descriptionValue != nil {
            stackView.addArrangedSubview(label)
        }
    }

    private func setData() {
        button.titleLabel?.text = titleValue
        button.setTitle(titleValue, for: .normal)
        label.text = descriptionValue

        if isHighlighted {
            button.backgroundColor = .systemOrange
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = .systemBackground
            button.setTitleColor(.systemOrange, for: .normal)

            button.layer.borderWidth = 2.0
            button.layer.borderColor = UIColor.systemOrange.cgColor
        }
    }

    // MARK: - Handlers
    @objc func onButtonSelected() {

        if traitCollection.userInterfaceStyle == .light && !isHighlighted {
            button.showLoading(color: .systemOrange)
        } else {
            button.showLoading()
        }

        onButtonClick?(titleValue)
    }
}
