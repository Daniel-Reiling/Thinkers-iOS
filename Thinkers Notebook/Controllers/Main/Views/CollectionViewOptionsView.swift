//
//  CollectionViewOptionsView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/9/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

protocol CollectionViewOptionsViewDelegate: AnyObject {
    func collectionViewOptionsView(_ optionsView: CollectionViewOptionsView, didSelectSortingOption currentSortingOption: CollectionSortType)
    func collectionViewOptionsView(_ optionsView: CollectionViewOptionsView, didSelectDisplayModeOption newDisplayMode: Bool)
}

class CollectionViewOptionsView: UIView {

    // MARK: - UI
    lazy private var sortButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Sort by: \(CollectionSortType.defaultSorting.rawValue)", for: .normal)
        button.tintColor = .systemOrange
        button.addTarget(self, action: #selector(onSort), for: .touchUpInside)
        let smallConfiguration = UIImage.SymbolConfiguration(scale: .medium)
        let symbol = UIImage(systemSymbol: .lineHorizontal3DecreaseCircle, withConfiguration: smallConfiguration)
        button.setImage(symbol, for: .normal)
        button.setInsets(forContentPadding: UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4), imageTitlePadding: 4)
        button.titleLabel?.font = UIFont.preferredFont(for: .body, weight: .regular)
        return button
    }()

    lazy private var displayModeButton: UIButton = {
        let button = UIButton(type: .system)
        let smallConfiguration = UIImage.SymbolConfiguration(scale: .medium)
        let symbol = UIImage(systemSymbol: .listDash, withConfiguration: smallConfiguration)
        button.setImage(symbol, for: .normal)
        button.tintColor = .systemOrange
        button.setInsets(forContentPadding: UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5), imageTitlePadding: 0.0)
        button.layer.cornerRadius = 5
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(onDisplayMode), for: .touchUpInside)
        return button
    }()

    private var blurredBackground: UIView = {
        let blur = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        return blurView
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
    }()

    private let topMaskingView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        return view
    }()

    // MARK: - Public Methods
    public weak var delegate: CollectionViewOptionsViewDelegate?

    // MARK: - Private Proprties
    private var sortType: CollectionSortType = CollectionSortType.defaultSorting
    private var displayModeIsList = false

    // MARK: - Initializers
    convenience init(shouldBlurBackground: Bool = false) {
        self.init(frame: CGRect.zero)

        if !shouldBlurBackground {
            blurredBackground.removeFromSuperview()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let height = bounds.height
        topMaskingView.frame = CGRect(x: 0, y: 0, width: bounds.width, height: height + 0.25)
    }

    // MARK: - Public Methods
    func configure(newSortType: CollectionSortType, isList: Bool) {
        sortType = newSortType
        displayModeIsList = isList
        updateUI()
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .clear

        mask = topMaskingView

        addSubview(blurredBackground)
        blurredBackground.addConstraintFill()

        addSubview(sortButton)
        sortButton.addConstraintCenteringX()
        sortButton.addConstraintFromBottom(8)

        addSubview(displayModeButton)
        displayModeButton.addConstraintFromBottom(8)
        displayModeButton.addConstraintFromRight(20)

        addSubview(separatorView)
        separatorView.addConstraint(fromLeft: 0, toRight: 0)
        separatorView.addConstraintHeight(0.25)
        separatorView.addConstraintFromBottom(-0.25)
    }

    private func updateUI() {
        sortButton.setTitle("Sort by: \(sortType.rawValue)", for: .normal)
        displayModeButton.backgroundColor = displayModeIsList ? .systemOrange : .clear
        displayModeButton.tintColor = displayModeIsList ? .systemBackground : .systemOrange
    }

    // MARK: - Handlers
    @objc func onSort() {
        delegate?.collectionViewOptionsView(self, didSelectSortingOption: sortType)
    }

    @objc func onDisplayMode() {
        displayModeIsList.toggle()
        updateUI()
        delegate?.collectionViewOptionsView(self, didSelectDisplayModeOption: displayModeIsList)
    }
}
