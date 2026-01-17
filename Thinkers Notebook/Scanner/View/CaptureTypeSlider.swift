//
//  CaptureTypeSlider.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 9/2/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

enum TNCaptureType: String, CaseIterable {
    case thinkersNotebook = "THINKERS Notebook"
    case otherNotebook = "Other Notebook"
}

class CaptureTypeSlider: UIView {

    // MARK: - UI
    var collectionView: UICollectionView!

    // MARK: - Private Properties
    private var options = [
        TNCaptureType.thinkersNotebook.rawValue,
        TNCaptureType.otherNotebook.rawValue
    ]

    // MARK: - Public Properties
    var captureOptionUpdated: ((TNCaptureType) -> Void)?

    private var hasLayedSubviews = false
    private var hasSetOffset = false
    private var initialOffset: CGFloat?

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)

        setupCollectionView()
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    // MARK: - Public Methods
    func set(_ captureType: TNCaptureType) {
        let index = options.firstIndex(of: captureType.rawValue) ?? 0
        let offset = index == 0 ? 0 : 144
        collectionView.layoutIfNeeded()
        collectionView.contentOffset = CGPoint(x: offset, y: 0)
    }

    // MARK: - Private Methods
    private func setupCollectionView() {

        let layout = UPCarouselFlowLayout()
        layout.scrollDirection = .horizontal
        layout.spacingMode = .fixed(spacing: 0)
        layout.itemSize = CGSize(width: 180, height: 50)

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(cellType: SimpleTextCollectionViewCell.self)
        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.showsVerticalScrollIndicator = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.isPagingEnabled = true
    }

    private func setupUI() {
        backgroundColor = .black
        addSubview(collectionView)
        collectionView.addConstraintFill()
    }

    private func updateCaptureOption(_ optionIndex: Int) {
        guard let option = TNCaptureType(rawValue: options[optionIndex]) else { return }
        print("UPDATE: \(option.rawValue)")
        captureOptionUpdated?(option)
    }
}

// MARK: - UICollectionViewDataSource
extension CaptureTypeSlider: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return options.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: SimpleTextCollectionViewCell.self)
        cell.label.text = options[indexPath.row]
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension CaptureTypeSlider: UICollectionViewDelegate {

}

// MARK: - UIScrollViewDelegate
extension CaptureTypeSlider: UIScrollViewDelegate {
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let centerPoint = CGPoint(x: collectionView.bounds.midX, y: collectionView.bounds.midY)
        updateCaptureOption(collectionView.indexPathForItem(at: centerPoint)?.row ?? 0)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension CaptureTypeSlider: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        let leftInset = (collectionView.bounds.width / 2) - (180 / 2)
        let rightInset = leftInset
        return UIEdgeInsets(top: 0, left: leftInset, bottom: 0, right: rightInset)
    }
}
