//
//  NoteTagsView.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 7/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

protocol NoteTagsViewDelegate: AnyObject {
    func didSelectTag(_ tag: String)
}

class NoteTagsView: UIView {

    enum TagType {
        case user
        case system
    }

    // MARK: - UI
    private var collectionView: UICollectionView!
    private var tags: [String] = []

    // MARK: - Private Properties
    private var tagType: TagType

    // MARK: - Public Properties
    weak var delegate: NoteTagsViewDelegate?

    // MARK: - UIView
    init(tagType: TagType) {
        self.tagType = tagType
        super.init(frame: .zero)
        setupCollectionView()
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(withTags tags: [String]) {
        self.tags = tags
        self.collectionView.reloadData()
        self.collectionView.layoutIfNeeded()
    }

    // MARK: - Private Methods
    private func setupCollectionView() {
        collectionView = DynamicHeightCollectionView(frame: CGRect.zero, collectionViewLayout: CollectionViewFlowLayout())
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false

        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.register(NoteTagCollectionViewCell.self, forCellWithReuseIdentifier: NoteTagCollectionViewCell.reuseIdentifier)
    }

    private func setupUI() {
        addSubview(collectionView)
        collectionView.addConstraintFromTop(10.0, toBottom: 10.0)
        collectionView.addConstraint(fromLeft: 16.0, toRight: 16.0)
    }
}

// MARK: - UICollectionViewDataSource
extension NoteTagsView: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return tags.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: NoteTagCollectionViewCell.reuseIdentifier, for: indexPath) as? NoteTagCollectionViewCell else { return UICollectionViewCell() }
        cell.tagLabel.text = tags[indexPath.row]
        if tagType == .system {
            cell.displaySystemTags()
        } else {
            cell.displayUserTags()
        }
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension NoteTagsView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let tag = tags[indexPath.row]
        delegate?.didSelectTag(tag)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension NoteTagsView: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let text = tags[indexPath.row]
        let textSize = text.size(withAttributes: [.font: UIFont.systemFont(ofSize: 15.0, weight: .medium)])
        let width = textSize.width + 14
        return CGSize(width: width, height: 26.0)
    }
}
