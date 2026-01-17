//
//  NoteTagEditTableViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 5/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class NoteTagEditTableViewCell: UITableViewCell, Reusable {

    static let reuseIdentifier = "NoteTagEditTableViewCellID"

    // MARK: - UI
    private var collectionView: UICollectionView!
    private var infoLabel: UILabel = {
        let label = UILabel()
        label.text = "Tags"
        label.font = UIFont.systemFont(ofSize: 12.0, weight: .regular)
        label.textColor = .secondaryLabel
        return label
    }()

    private var emptyListLabel: UILabel = {
        let label = UILabel()
        label.text = "Tags"
        label.textColor = .secondaryLabel
        return label
    }()

    // MARK: - Private Properties
    var tags: [String] = []

    // MARK: - UITableViewCell
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)

        setupCollectionView()
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func configure(withTags tags: [String]?) {
        if let tags = tags, !tags.isEmpty {
            infoLabel.isHidden = false
            emptyListLabel.isHidden = true
            self.tags = tags
            self.collectionView.reloadData()
            self.collectionView.layoutIfNeeded()
        } else {
            infoLabel.isHidden = true
            emptyListLabel.isHidden = false
            self.tags = []
            self.collectionView.reloadData()
            self.collectionView.layoutIfNeeded()
        }
    }

    func getTags() -> [String] {
        return tags
    }

    // MARK: - Private Methods
    private func setupCollectionView() {
        collectionView = DynamicHeightCollectionView(frame: CGRect.zero, collectionViewLayout: CollectionViewFlowLayout())
        collectionView.isUserInteractionEnabled = false
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(NoteTagCollectionViewCell.self, forCellWithReuseIdentifier: NoteTagCollectionViewCell.reuseIdentifier)
    }

    private func setupUI() {
        accessoryType = .disclosureIndicator
        textLabel?.textColor = .secondaryLabel

        addSubview(emptyListLabel)
        emptyListLabel.addConstraintCenteringY()
        emptyListLabel.addConstraintFromLeft(16.0)

        addSubview(infoLabel)
        infoLabel.addConstraintFromTop(10.0)
        infoLabel.addConstraint(fromLeft: 16.0, toRight: 16.0)

        addSubview(collectionView)
        collectionView.addConstraintFromViewBottom(infoLabel, distance: 10.0)
        collectionView.addConstraintFromBottom(10.0)
        collectionView.addConstraint(fromLeft: 16.0, toRight: 32.0)
    }
}

// MARK: - UICollectionViewDataSource
extension NoteTagEditTableViewCell: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return tags.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: NoteTagCollectionViewCell.reuseIdentifier, for: indexPath) as? NoteTagCollectionViewCell else { return UICollectionViewCell() }
        cell.tagLabel.text = tags[indexPath.row]
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension NoteTagEditTableViewCell: UICollectionViewDelegate {

}

// MARK: - UICollectionViewDelegateFlowLayout
extension NoteTagEditTableViewCell: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let text = tags[indexPath.row]
        let textSize = text.size(withAttributes: [.font: UIFont.systemFont(ofSize: 15.0, weight: .medium)])
        let width = textSize.width + 14
        return CGSize(width: width, height: 26.0)
    }
}
