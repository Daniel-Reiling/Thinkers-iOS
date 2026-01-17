//
//  BaseDiffable.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 31/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class BaseDiffable<Section: Hashable, Item: Hashable>: UICollectionViewDiffableDataSource<Section, Item> {
    
    var emptyView: UIView?
    weak var superView: UIView?
    var constraintsSetup: ((UIView) -> Void)?
    
    override func apply(
        _ snapshot: NSDiffableDataSourceSnapshot<Section, Item>,
        animatingDifferences: Bool = true,
        completion: (() -> Void)? = nil) {
        
        super.apply(snapshot, animatingDifferences: animatingDifferences, completion: completion)
        
        if snapshot.itemIdentifiers.isEmpty {
            showEmptyViewIfNeeded()
        } else {
            emptyView?.removeFromSuperview()
        }
    }
    
    func showEmptyViewIfNeeded() {
        let shouldShow = snapshot().itemIdentifiers.isEmpty && emptyView?.superview == nil
        
        if shouldShow, let emptyView = emptyView {
            superView?.addSubview(emptyView)
            constraintsSetup?(emptyView)
        }
    }
}
