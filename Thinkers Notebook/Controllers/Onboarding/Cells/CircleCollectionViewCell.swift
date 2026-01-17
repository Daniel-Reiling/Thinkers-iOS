//
//  CircleCollectionViewCell.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 8/28/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import SwiftUI
import UIKit

struct CircleView: View {

    @ObservedObject var viewModel: OnboardingFolderViewModel

    var body: some View {
        Image(uiImage: viewModel.image ?? UIImage())
            .resizable()
            .aspectRatio(contentMode: .fill)
            .background(Color(viewModel.color ?? .gray))
            .clipShape(Circle())
            .drawingGroup()
    }
}

class CircleCollectionViewCell: UICollectionViewCell, Reusable {

    // MARK: - UI
    lazy var circleView: UIView = {
        let view = UIView()
        let viewController = UIHostingController(rootView: CircleView(viewModel: viewModel))
        view.addSubview(viewController.view)
        viewController.view.backgroundColor = .customSystemBackground
        viewController.view.addConstraintFill()
        return view
    }()

    let viewModel = OnboardingFolderViewModel()

    // MARK: - Initializers
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
    }

    // MARK: - Private Methods
    private func setupUI() {
        backgroundColor = .customSystemBackground
        circleView.backgroundColor = .customSystemBackground
        contentView.addSubview(circleView)
        circleView.addConstraintHeight(50)
        circleView.addConstraintWidth(50)
        circleView.addConstraintFromTop(0)
        circleView.addConstraintCenteringX()
    }
}
