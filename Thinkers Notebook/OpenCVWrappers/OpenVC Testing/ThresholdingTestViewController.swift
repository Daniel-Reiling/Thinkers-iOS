//
//  ThresholdingTestViewController.swift
//  Thinkers Notebook
//
//  Created by Daniel Reiling on 11/6/20.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import UIKit

class ThresholdingTestViewController: UIViewController {

    lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    // MARK: - Private Properties
    private var imageToTest = UIImage(named: "test_two")!

    // MARK: - UIViewController
    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        runTest()
    }

    // MARK: - Private Methods
    private func setupUI() {
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func runTest() {
        let thresholdedImage = OpenCVWrapper.processImage(forOptionBlackAndWhite: imageToTest)
        imageView.image = thresholdedImage
    }
}
