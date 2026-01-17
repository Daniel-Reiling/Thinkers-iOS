//
//  FilterSelectionView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/3/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

protocol FilterSelectionViewDelegate: AnyObject {
    func filterSelectionView(_ filterSelectionView: FilterSelectionView, didSelectNewFilter filter: ImageFilter)
}

class FilterSelectionView: UIView {

    enum Constants {
        static let cellSize = CGSize(width: 60, height: 72)
        static let cellSpacing: CGFloat = 10
    }

    // MARK: - Types
    enum Section {
        case main
    }

    // MARK: - UI
    let backgroundBlurredView: UIView = {
        let blurEffect = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blurEffect)
        return blurView
    }()

    // MARK: - Public Properties
    weak var delegate: FilterSelectionViewDelegate?

    // MARK: - Private Properties
    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<Section, ImageFilter>!

    private var filters: [ImageFilter] = [.color, .grayscale, .blackAndWhite, .photo]
    private var selectedFilterType = ImageFilter.photo

    // MARK: - Initializers
    init() {
        super.init(frame: CGRect.zero)

        setupCollectionView()
        configureDataSource()
        setupUI()
        updateUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIView
    override func layoutSubviews() {
        super.layoutSubviews()
        centerItemsInCollectionView(cellSize: Constants.cellSize, numberOfItems: filters.count, spaceBetweenCell: Constants.cellSpacing, collectionView: collectionView)
    }

    // MARK: - Private Methods
    private func setupCollectionView() {

        let layout = UICollectionViewFlowLayout()
        layout.itemSize = Constants.cellSize
        layout.minimumInteritemSpacing = Constants.cellSpacing

        collectionView = UICollectionView(frame: CGRect.zero, collectionViewLayout: layout)
        collectionView.register(cellType: FilterCollectionViewCell.self)
        collectionView.delegate = self
        collectionView.backgroundColor = .clear
    }

    private func setupUI() {
        backgroundColor = .clear

        addSubview(backgroundBlurredView)
        backgroundBlurredView.addConstraintFill()

        addSubview(collectionView)
        collectionView.addConstraintFill()

        let separatorView = UIView()
        separatorView.backgroundColor = .separator

        addSubview(separatorView)
        separatorView.addConstraintFromTop(0)
        separatorView.addConstraintHeight(0.25)
        separatorView.addConstraint(fromLeft: 0.0, toRight: 0.0)
    }
}

// MARK: - UICollectionViewDataSource
extension FilterSelectionView {

    private func configureDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Section, ImageFilter>(collectionView: collectionView, cellProvider: { [weak self] (collectionView, indexPath, type) -> UICollectionViewCell? in
            guard let self = self else { return nil }
            let cell = collectionView.dequeueReusableCell(for: indexPath, cellType: FilterCollectionViewCell.self)
            cell.configure(withImage: type.filterImage, isSelected: type == self.selectedFilterType)
            return cell
        })
    }

    private func updateUI() {
        var snapshot = NSDiffableDataSourceSnapshot<Section, ImageFilter>()
        snapshot.appendSections([.main])
        snapshot.appendItems(ImageFilter.allCases)
        dataSource.apply(snapshot, animatingDifferences: false, completion: nil)
    }

    private func centerItemsInCollectionView(cellSize: CGSize, numberOfItems: Int, spaceBetweenCell: CGFloat, collectionView: UICollectionView) {
        let totalWidth = cellSize.width * CGFloat(numberOfItems)
        let totalSpacingWidth = spaceBetweenCell * CGFloat(numberOfItems - 1)
        let horizontalInset = (collectionView.frame.width - (totalWidth + CGFloat(totalSpacingWidth))) / 2
        let verticalInset = (collectionView.frame.height - cellSize.height) / 2
        collectionView.contentInset = UIEdgeInsets(top: verticalInset, left: horizontalInset, bottom: verticalInset, right: horizontalInset)
    }

    // MARK: - Public Methods
    func refresh() {
        updateUI()
    }
}

// MARK: - UICollectionViewDelegate
extension FilterSelectionView: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let type = filters[indexPath.row]
        delegate?.filterSelectionView(self, didSelectNewFilter: type)
        selectedFilterType = type
        collectionView.reloadData()
    }
}
