//
//  PreviewSlideshowView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/7/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation
import UIKit

protocol PreviewSlideshowViewDelegate: AnyObject {
    func previewSlideshow(_ previewSlideshow: PreviewSlideshowView, didSelectImage image: String)
}

class PreviewSlideshowView: UIView {

    // MARK: - UI
    private var collectionView: UICollectionView!
    private var images: [String] = []
    private var currentSelected = 0

    // MARK: - Public Properties
    weak var delegate: PreviewSlideshowViewDelegate?

    var currentIndex: Int {
        return currentSelected
    }

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCollectionView()
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Private Methods
    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        collectionView = UICollectionView(frame: CGRect.zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.register(cellType: ImagePreviewCollectionViewCell.self)
    }

    private func setupUI() {
        addSubview(collectionView)
        collectionView.addConstraintFill()
    }

    // MARK: - Public Methods
    func configureWith(_ images: [String]) {
        self.images = images
        currentSelected = 0
        collectionView.reloadData()
        collectionView.layoutIfNeeded()
    }
}

// MARK: - UICollectionViewDataSource
extension PreviewSlideshowView: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: ImagePreviewCollectionViewCell.self)
        cell.imageView.setImage(withStorageName: images[indexPath.row], downsampling: .small)
        cell.setSelected(currentSelected == indexPath.row)
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension PreviewSlideshowView: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {

        // UnHiglight old cell
        guard let oldCell = collectionView.cellForItem(at: IndexPath(row: currentSelected, section: 0)) as? ImagePreviewCollectionViewCell else { return }
        oldCell.setSelected(false)

        // Highlight new cell
        guard let newCell = collectionView.cellForItem(at: indexPath) as? ImagePreviewCollectionViewCell else { return }
        newCell.setSelected(true)

        // Update large image to new image
        currentSelected = indexPath.row
        delegate?.previewSlideshow(self, didSelectImage: images[currentSelected])
    }

}

// MARK: - UICollectionViewFlowLayoutDelegate
extension PreviewSlideshowView: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {

        let cellCount: CGFloat = CGFloat(images.count)
        let cellWidth: CGFloat = 44.0
        let cellSpacing: CGFloat = 6.0

        let totalCellWidth = (cellCount * cellWidth)
        let totalCellSpacing = (cellSpacing * cellCount - 1)
        let totalWidth = totalCellWidth + totalCellSpacing

        if totalWidth >= collectionView.frame.size.width {
            collectionView.isScrollEnabled = true
            return UIEdgeInsets(top: 0, left: 16.0, bottom: 0, right: 16.0)
        } else {
            collectionView.isScrollEnabled = false
            let centeringInset = (collectionView.frame.size.width - totalWidth) / 2
            return UIEdgeInsets(top: 0, left: centeringInset, bottom: 0, right: centeringInset)
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 44.0, height: 44.0)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 6
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}
