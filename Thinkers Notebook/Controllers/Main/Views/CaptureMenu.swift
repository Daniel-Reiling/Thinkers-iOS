//
//  CaptureMenu.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 4/30/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

protocol CaptureMenuDelegate: AnyObject {
    func captureMenu(_ captureMenu: CaptureMenu, didChooseCaptureType captureType: NoteType)
}

class CaptureMenu: UIView {

    // MARK: - UI
    private var backgroundBlurredView: UIView = {
        let blur = UIBlurEffect(style: .systemChromeMaterial)
        let blurView = UIVisualEffectView(effect: blur)
        return blurView
    }()

    var maskingView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        return view
    }()

    private var collectionView: UICollectionView!

    // MARK: - Public Properties
    weak var delegate: CaptureMenuDelegate?

    // MARK: - Private Properties
    private var noteTypes = [
        NoteType.thinkersNote,
        NoteType.photoNote,
        NoteType.documentNote,
        NoteType.audioNote,
        NoteType.videoNote,
        NoteType.whiteboardNote,
        NoteType.textNote
    ]

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupCollectionView()
        preloadImages()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UIView
    override func layoutSubviews() {
        super.layoutSubviews()

        backgroundBlurredView.frame = self.bounds
    }

    // MARK: - Private Methods
    private func setupUI() {
        // Create top rounded corners
        layer.cornerRadius = 10.0
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        clipsToBounds = true

        // Add burred view for background
        addSubview(backgroundBlurredView)

        mask = maskingView
        maskingView.frame = self.bounds
    }

    private func setupCollectionView() {
        collectionView = UICollectionView(frame: self.frame, collectionViewLayout: createLayout())
        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.backgroundColor = .clear

        collectionView.register(CaptureOptionCollectionViewCell.self, forCellWithReuseIdentifier: CaptureOptionCollectionViewCell.reuseIdentifier)

        addSubview(collectionView)
        collectionView.addConstraint(fromLeft: 0.0, toRight: 0.0)
        collectionView.addConstraintFromTop(0.0, toBottom: 0.0)
    }

    private func createLayout() -> UICollectionViewLayout {

        let itemSize = NSCollectionLayoutSize(widthDimension: .absolute(80), heightDimension: .absolute(80))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(widthDimension: .absolute(80), heightDimension: .absolute(80))
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitem: item, count: 1)

        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuous

        let spacing: CGFloat = 8
        section.interGroupSpacing = spacing
        section.contentInsets = NSDirectionalEdgeInsets(top: 20.0, leading: spacing, bottom: 0.0, trailing: spacing)

        return UICollectionViewCompositionalLayout(section: section)
    }

    private func preloadImages() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.noteTypes.forEach({ type in _ = type.badge() })
            self?.noteTypes.forEach({ type in _ = type.grayBadge() })
        }
    }

    // MARK: - Public Methods
    func refreshOptions() {
        collectionView.reloadData()
    }
}

// MARK: - UICollectionViewDataSource
extension CaptureMenu: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return noteTypes.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CaptureOptionCollectionViewCell.reuseIdentifier, for: indexPath)
            as? CaptureOptionCollectionViewCell else { return UICollectionViewCell() }

        let type = noteTypes[indexPath.row]
        cell.configure(forNoteType: type)
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension CaptureMenu: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let type = noteTypes[indexPath.row]
        delegate?.captureMenu(self, didChooseCaptureType: type)
    }
}
